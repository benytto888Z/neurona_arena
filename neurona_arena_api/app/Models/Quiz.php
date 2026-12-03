<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Support\Str;

class Quiz extends Model
{
    use HasFactory;

    protected $fillable = [
        'quiz_id', 'title', 'description', 'user_id', 'category_id', 'subcategory_id',
        'language', 'source', 'status', 'difficulty', 'game_mode', 'is_public',
        'play_count', 'deepseek_prompt',
    ];

    protected $casts = [
        'is_public' => 'boolean',
        'play_count' => 'integer',
    ];

    // Route key binding personnalisé
    public function getRouteKeyName(): string
    {
        return 'quiz_id';
    }

    // =========================================================
    // BOOT : génération automatique du quiz_id
    // =========================================================
    protected static function boot(): void
    {
        parent::boot();

        static::creating(function (Quiz $quiz) {
            if (empty($quiz->quiz_id)) {
                $quiz->quiz_id = self::generateQuizId($quiz);
            }

            // Validation intégrité catégorie/sous-catégorie
            self::validateCategorySubcategory($quiz);
        });

        static::updating(function (Quiz $quiz) {
            self::validateCategorySubcategory($quiz);
        });
    }

    /**
     * Valider que subcategory_id appartient bien à category_id
     * @throws \Illuminate\Database\QueryException
     */
    protected static function validateCategorySubcategory(Quiz $quiz): void
    {
        // Si pas de sous-catégorie, rien à valider
        if (empty($quiz->subcategory_id)) {
            return;
        }

        // Si sous-catégorie existe mais pas de catégorie parente → erreur
        if (empty($quiz->category_id)) {
            throw new \Illuminate\Database\QueryException(
                'Validation error',
                'Une sous-catégorie doit être associée à une catégorie parente',
                new \Exception()
            );
        }

        $subcategory = SubCategory::find($quiz->subcategory_id);

        if (!$subcategory) {
            throw new \Illuminate\Database\QueryException(
                'Validation error',
                'Sous-catégorie introuvable',
                new \Exception()
            );
        }

        if ($subcategory->category_id != $quiz->category_id) {
            throw new \Illuminate\Database\QueryException(
                'Validation error',
                sprintf(
                    'La sous-catégorie "%s" n\'appartient pas à la catégorie "%s"',
                    $subcategory->name,
                    Category::find($quiz->category_id)?->name ?? 'inconnue'
                ),
                new \Exception()
            );
        }
    }

    public static function generateQuizId(?Quiz $quiz = null): string
    {
        $safeAlpha = 'ABCDEFGHJKMNPQRSTUVWXYZ';
        $safeNums = '0123456789';

        do {
            $prefix = 'NA';
            $catPrefix = 'XX';

            if ($quiz && $quiz->category_id) {
                $category = Category::find($quiz->category_id);
                if ($category) {
                    $catPrefix = strtoupper(substr(preg_replace('/[^A-Z]/i', '', $category->name), 0, 2));
                    $catPrefix = str_pad($catPrefix, 2, 'X');
                }
            }

            $numbers = '';
            for ($i = 0; $i < 4; $i++) {
                $numbers .= $safeNums[random_int(0, 9)];
            }

            $suffix = '';
            for ($i = 0; $i < 4; $i++) {
                $suffix .= $safeAlpha[random_int(0, strlen($safeAlpha) - 1)];
            }

            $quizId = $prefix . $catPrefix . $numbers . $suffix;
        } while (self::where('quiz_id', $quizId)->exists());

        return $quizId;
    }

    // =========================================================
    // RELATIONS
    // =========================================================

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class, 'category_id');
    }

    public function subcategory(): BelongsTo
    {
        return $this->belongsTo(SubCategory::class, 'subcategory_id');
    }

    public function questions(): HasMany
    {
        return $this->hasMany(Question::class)->orderBy('round_number')->orderBy('question_order');
    }

    public function questionsForRound(int $round): HasMany
    {
        return $this->hasMany(Question::class)
            ->where('round_number', $round)
            ->orderBy('question_order');
    }

    public function shares(): HasMany
    {
        return $this->hasMany(QuizShare::class);
    }

    // =========================================================
    // SCOPES
    // =========================================================

    public function scopePublished($query)
    {
        return $query->where('status', 'published');
    }

    public function scopePublic($query)
    {
        return $query->where('is_public', true);
    }

    // =========================================================
    // ACCESSORS
    // =========================================================

    public function getCategoryFullNameAttribute(): string
    {
        if ($this->subcategory) {
            return ($this->category?->name ?? '') . ' > ' . $this->subcategory->name;
        }
        return $this->category?->name ?? 'Culture Générale';
    }

    public function getQuestionsCountByRoundAttribute(): array
    {
        return $this->questions()
            ->selectRaw('round_number, COUNT(*) as count')
            ->groupBy('round_number')
            ->pluck('count', 'round_number')
            ->toArray();
    }

    public function getIsCompleteAttribute(): bool
    {
        $mode = $this->game_mode;
        $required = [
            '4_players' => [1 => 9, 2 => 8, 3 => 6, 4 => 5],
            '3_players' => [1 => 9, 2 => 8, 3 => 6, 4 => 5],
            '2_players' => [1 => 7, 2 => 6, 3 => 5, 4 => 5],
            '1_player'  => [1 => 6, 2 => 5, 3 => 4, 4 => 5],
        ];

        $config = $required[$mode] ?? $required['3_players'];
        $counts = $this->questions->groupBy('round_number')->map->count();

        for ($r = 1; $r <= 4; $r++) {
            if (($counts->get($r, 0)) < $config[$r]) {
                return false;
            }
        }
        return true;
    }

    // =========================================================
    // MÉTHODES MÉTIER
    // =========================================================

    public function incrementPlayCount(): void
    {
        $this->increment('play_count');
    }



    public function publish(): bool
    {
        if (!$this->is_complete) {
            return false;
        }
        $this->update(['status' => 'published']);
        return true;
    }
}
