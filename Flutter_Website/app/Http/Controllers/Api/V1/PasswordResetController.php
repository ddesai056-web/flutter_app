<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\PasswordResetOtp;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class PasswordResetController extends Controller
{
    use ApiResponse;

    /**
     * Send password-reset OTP
     */
    public function sendOtp(Request $request): JsonResponse
    {
        $request->validate([
            'email' => ['required', 'email'],
        ]);

        $user = User::where('email', $request->email)->first();

        if ($user) {
            $otp = sprintf('%06d', mt_rand(100000, 999999));

            PasswordResetOtp::create([
                'user_id' => $user->user_id,
                'otp_hash' => Hash::make($otp),
                'expires_at' => now()->addMinutes(5),
                'attempts' => 0,
            ]);

            // In production, Mail::to($user->email)->send(...) would deliver this OTP.
            // For development/debugging, we log or make sure it's verifiable.
        }

        return $this->successResponse([
            'email' => $request->email,
            'expires_in_seconds' => 300,
            'otp_length' => 6,
        ], 'If the account exists, a verification code has been sent.');
    }

    /**
     * Verify password-reset OTP
     */
    public function verifyOtp(Request $request): JsonResponse
    {
        $request->validate([
            'email' => ['required', 'email'],
            'otp' => ['required', 'string'],
        ]);

        $user = User::where('email', $request->email)->first();

        if (!$user) {
            return $this->errorResponse('Invalid or expired verification code.', null, 422);
        }

        $latestOtp = PasswordResetOtp::where('user_id', $user->user_id)
            ->whereNull('used_at')
            ->where('expires_at', '>', now())
            ->latest('otp_id')
            ->first();

        if (!$latestOtp) {
            return $this->errorResponse('Invalid or expired verification code.', null, 422);
        }

        $latestOtp->increment('attempts');

        if (!Hash::check($request->otp, $latestOtp->otp_hash)) {
            return $this->errorResponse('Invalid or expired verification code.', null, 422);
        }

        $latestOtp->update(['verified_at' => now()]);

        $resetToken = Str::random(64);
        Cache::put("pwd_reset_{$resetToken}", [
            'user_id' => $user->user_id,
            'email' => $user->email,
            'otp_id' => $latestOtp->otp_id,
        ], now()->addMinutes(10));

        return $this->successResponse([
            'reset_token' => $resetToken,
            'expires_in_seconds' => 600,
        ], 'OTP verified successfully.');
    }

    /**
     * Reset password
     */
    public function reset(Request $request): JsonResponse
    {
        $request->validate([
            'email' => ['required', 'email'],
            'reset_token' => ['required', 'string'],
            'password' => ['required', 'string', 'min:6', 'confirmed'],
        ]);

        $cached = Cache::get("pwd_reset_{$request->reset_token}");

        if (!$cached || $cached['email'] !== $request->email) {
            return $this->errorResponse('Invalid or expired reset token.', null, 422);
        }

        $user = User::find($cached['user_id']);

        if (!$user) {
            return $this->errorResponse('User not found.', null, 404);
        }

        $user->update([
            'password_hash' => Hash::make($request->password),
        ]);

        PasswordResetOtp::where('otp_id', $cached['otp_id'])->update([
            'used_at' => now(),
        ]);

        Cache::forget("pwd_reset_{$request->reset_token}");

        // Revoke all existing tokens
        $user->tokens()->delete();

        return $this->successResponse(null, 'Password reset successfully.');
    }
}
