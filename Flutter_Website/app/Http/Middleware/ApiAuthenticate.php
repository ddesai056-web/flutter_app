<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Symfony\Component\HttpFoundation\Response;

class ApiAuthenticate
{
    /**
     * Handle an incoming request.
     *
     * @param  \Closure(\Illuminate\Http\Request): (\Symfony\Component\HttpFoundation\Response)  $next
     */
    public function handle(Request $request, Closure $next): Response
    {
        $user = null;

        // 1. Try Sanctum Bearer token
        if ($token = $request->bearerToken()) {
            $tokenModel = \Laravel\Sanctum\Sanctum::$personalAccessTokenModel;
            $accessToken = $tokenModel::findToken($token);
            if ($accessToken && $accessToken->tokenable) {
                $user = $accessToken->tokenable;
            }
        }

        // 2. Try session / web cookie (simple authentication support)
        if (!$user && Auth::guard('web')->check()) {
            $user = Auth::guard('web')->user();
        }

        if (!$user) {
            throw new AuthenticationException('Unauthenticated or missing/invalid token.');
        }

        if ($user->account_status !== 'active') {
            return response()->json([
                'success' => false,
                'message' => 'Account is inactive or blocked.',
                'errors' => null,
            ], 401);
        }

        Auth::setUser($user);
        $request->setUserResolver(fn() => $user);

        return $next($request);
    }
}
