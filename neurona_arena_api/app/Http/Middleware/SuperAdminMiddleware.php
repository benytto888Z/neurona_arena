<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class SuperAdminMiddleware
{
    public function handle(Request $request, Closure $next)
    {
        // L'utilisateur doit être connecté et avoir le rôle super_admin
        if (! $request->user() || ! $request->user()->isSuperAdmin()) {
            return response()->json([
                'message' => 'Accès réservé au Super Administrateur.',
            ], 403);
        }

        return $next($request);
    }
}
