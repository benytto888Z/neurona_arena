<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Question extends Model
{
    use HasFactory;
    protected $fillable = [
        'quiz_id', 'round_number', 'question_order', 'question_text',
        'media_type', 'media_url', 'difficulty', 'timer_seconds', 'explanation',
    ];

    protected $casts = [
        'round_number' => 'integer',
        'question_order' => 'integer',
        'timer_seconds' => 'integer',
    ];

    const ROUND_NAMES = [
        1 => 'La Sélection',
        2 => 'Hot Challenge',
        3 => 'Le Défi',
        4 => 'La Finale Ultime',
    ];

    const DEFAULT_TIMERS = [
        1 => 15,
        2 => 8,
        3 => 12,
        4 => 15,
    ];

    // =========================================================
    // RELATIONS
    // =========================================================

    public function quiz(): BelongsTo
    {
        return $this->belongsTo(Quiz::class);
    }

    public function answers(): HasMany
    {
        return $this->hasMany(Answer::class)->orderBy('letter');
    }

    // =========================================================
    // SCOPES
    // =========================================================

    public function scopeForRound($query, int $round)
    {
        return $query->where('round_number', $round);
    }

    // =========================================================
    // ACCESSORS
    // =========================================================

    public function getRoundNameAttribute(): string
    {
        return self::ROUND_NAMES[$this->round_number] ?? 'Round ' . $this->round_number;
    }

    public function getHasMediaAttribute(): bool
    {
        return $this->media_type !== 'none' && !empty($this->media_url);
    }

    public function correctAnswer(): ?Answer
    {
        return $this->answers->where('is_correct', true)->first();
    }
}
