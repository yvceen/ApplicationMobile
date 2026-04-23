<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class ParentOnly
{
    public function handle(Request $request, Closure $next)
    {
        $user = auth()->user();

        if (!$user) {
            return redirect()->route('login');
        }

        if ($user->role !== 'parent') {
            abort(403, 'Access denied.');
        }

        return $next($request);
    }
}
