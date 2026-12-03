<?php


return [
    /*
    |--------------------------------------------------------------------------
    | DeepSeek API Configuration
    |--------------------------------------------------------------------------
    */
    'api_key' => env('DEEPSEEK_API_KEY', ''),
    'api_url' => env('DEEPSEEK_API_URL', 'https://api.deepseek.com/chat/completions'),
    'model' => env('DEEPSEEK_MODEL', 'deepseek-v4-flash'),

    'max_tokens' => env('DEEPSEEK_MAX_TOKENS', 4096),
    'temperature' => env('DEEPSEEK_TEMPERATURE', 0.7),
    'timeout' => env('DEEPSEEK_TIMEOUT', 360),

    /*
    |--------------------------------------------------------------------------
    | Nombre de questions par round selon le mode de jeu
    |--------------------------------------------------------------------------
    */
    'questions_per_round' => [
        '4_players' => [1 => 9, 2 => 8, 3 => 6, 4 => 5],
        '3_players' => [1 => 9, 2 => 8, 3 => 6, 4 => 5],
        '2_players' => [1 => 7, 2 => 6, 3 => 5, 4 => 5],
        '1_player' => [1 => 6, 2 => 5, 3 => 4, 4 => 5],
    ],

    /*
    |--------------------------------------------------------------------------
    | Noms des rounds
    |--------------------------------------------------------------------------
    */
    'round_names' => [
        1 => 'La Sélection',
        2 => 'Hot Challenge',
        3 => 'Le Défi',
        4 => 'La Finale Ultime',
    ],

    /*
    |--------------------------------------------------------------------------
    | Difficulté suggérée par round
    |--------------------------------------------------------------------------
    */
    'round_difficulty' => [
        1 => 'facile à moyen',
        2 => 'moyen',
        3 => 'moyen à difficile',
        4 => 'difficile',
    ],
];
