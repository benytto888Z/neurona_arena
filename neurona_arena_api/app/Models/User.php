<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'name', 'email', 'password', 'avatar', 'role',
    ];

    protected $hidden = [
        'password', 'remember_token',
    ];

    protected $casts = [
        'email_verified_at' => 'datetime',
        'password' => 'hashed',
    ];

    // =========================================================
    // RELATIONS
    // =========================================================

    public function quizzes(): HasMany
    {
        return $this->hasMany(Quiz::class)->latest();
    }

    public function publishedQuizzes(): HasMany
    {
        return $this->hasMany(Quiz::class)->where('status', 'published');
    }

    public function sharedQuizzes()
    {
        return $this->belongsToMany(Quiz::class, 'quiz_shares', 'shared_to', 'quiz_id')
            ->withPivot('permission', 'share_code', 'is_active')
            ->withTimestamps();
    }

    // =========================================================
    // ACCESSORS
    // =========================================================

    public function getIsAdminAttribute(): bool
    {
        return $this->role === 'super_admin';
    }

    public function getDashboardStatsAttribute(): array
    {
        return [
            'total_quizzes' => $this->quizzes()->count(),
            'published_quizzes' => $this->quizzes()->where('status', 'published')->count(),
            'draft_quizzes' => $this->quizzes()->where('status', 'draft')->count(),
            'total_plays' => $this->quizzes()->sum('play_count'),
            'public_quizzes' => $this->quizzes()->where('is_public', true)->count(),
        ];
    }

    public function isSuperAdmin(): bool
    {
        return $this->role === 'super_admin';
    }
}
