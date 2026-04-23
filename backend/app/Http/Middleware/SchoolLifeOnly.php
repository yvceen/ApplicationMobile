<?php

namespace App\Http\Middleware;

use App\Models\User;
use Closure;
use Illuminate\Http\Request;

class SchoolLifeOnly
{
    public function handle(Request $request, Closure $next)
    {
        $user = $request->user();

        if (!$user || $user->role !== User::ROLE_SCHOOL_LIFE) {
            abort(403, 'School life staff only.');
        }

        return $next($request);
    }
}
