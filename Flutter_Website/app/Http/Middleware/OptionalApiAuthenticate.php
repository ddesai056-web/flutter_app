<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Symfony\Component\HttpFoundation\Response;

class OptionalApiAuthenticate
{
    /**
     * Handle an incoming request.
     *
     * @param  \Closure(\Illuminate\Http\Request): (\Symfony\Component\HttpFoundation\Response)  $next
     */
    public function handle(Request $request, Closure $next): Response
    {
        $user = null;

        if ($token = $request->bearerToken()) {
            $tokenModel = \Laravel\Sanctum\Sanctum::$personalAccessTokenModel;
            $accessToken = $tokenModel::findToken($token);
            if ($accessToken && $accessToken->tokenable) {
                $user = $accessToken->tokenable;
            }
        }

        if (!$user && Auth::guard('web')->check()) {
            $user = Auth::guard('web')->user();
        }

        if ($user && $user->account_status === 'active') {
            Auth::setUser($user);
            $request->setUserResolver(fn() => $user);
        }

        return $next($request);
    }
}
