<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class DirectorOnly
{
    public function handle(Request $request, Closure $next)
    {
        $user = $request->user();

        if (!$user || $user->role !== 'director') {
            abort(403, 'Access denied.');
        }

        return $next($request);
    }
}
