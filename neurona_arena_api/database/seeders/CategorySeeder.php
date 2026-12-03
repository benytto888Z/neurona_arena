<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\SubCategory;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        // =========================================================
        // 1. CULTURE GÉNÉRALE
        // =========================================================
        $culture = Category::create([
            'name' => 'Culture Générale',
            'slug' => 'culture-generale',
            'description' => 'Testez vos connaissances dans tous les domaines',
            'icon' => '🌍',
            'color' => '#3b82f6',
            'is_active' => true,
            'sort_order' => 1,
        ]);

        SubCategory::create(['category_id' => $culture->id, 'name' => 'Histoire', 'slug' => 'histoire', 'description' => 'Les grands événements et personnages historiques', 'is_active' => true, 'sort_order' => 1]);
        SubCategory::create(['category_id' => $culture->id, 'name' => 'Géographie', 'slug' => 'geographie', 'description' => 'Capitales, drapeaux, montagnes et océans', 'is_active' => true, 'sort_order' => 2]);
        SubCategory::create(['category_id' => $culture->id, 'name' => 'Art et Littérature', 'slug' => 'art-litterature', 'description' => 'Peinture, sculpture, romans et poésie', 'is_active' => true, 'sort_order' => 3]);
        SubCategory::create(['category_id' => $culture->id, 'name' => 'Sciences', 'slug' => 'sciences', 'description' => 'Biologie, chimie, physique et astronomie', 'is_active' => true, 'sort_order' => 4]);
        SubCategory::create(['category_id' => $culture->id, 'name' => 'Philosophie', 'slug' => 'philosophie', 'description' => 'Grands penseurs et courants de pensée', 'is_active' => true, 'sort_order' => 5]);
        SubCategory::create(['category_id' => $culture->id, 'name' => 'Politique et Économie', 'slug' => 'politique-economie', 'description' => 'Systèmes politiques, dirigeants et concepts économiques', 'is_active' => true, 'sort_order' => 6]);
        SubCategory::create(['category_id' => $culture->id, 'name' => 'Religion et Mythologie', 'slug' => 'religion-mythologie', 'description' => 'Croyances, dieux et mythes du monde', 'is_active' => true, 'sort_order' => 7]);
        SubCategory::create(['category_id' => $culture->id, 'name' => 'Inventions et Découvertes', 'slug' => 'inventions-decouvertes', 'description' => 'Les innovations qui ont changé le monde', 'is_active' => true, 'sort_order' => 8]);

        // =========================================================
        // 2. SPORT
        // =========================================================
        $sport = Category::create([
            'name' => 'Sport',
            'slug' => 'sport',
            'description' => 'Tous les sports, compétitions et athlètes',
            'icon' => '⚽',
            'color' => '#10b981',
            'is_active' => true,
            'sort_order' => 2,
        ]);

        SubCategory::create(['category_id' => $sport->id, 'name' => 'Football', 'slug' => 'football', 'description' => 'Ligue des Champions, Coupe du Monde, légendes', 'is_active' => true, 'sort_order' => 1]);
        SubCategory::create(['category_id' => $sport->id, 'name' => 'Basketball', 'slug' => 'basketball', 'description' => 'NBA, Michael Jordan, LeBron James', 'is_active' => true, 'sort_order' => 2]);
        SubCategory::create(['category_id' => $sport->id, 'name' => 'Tennis', 'slug' => 'tennis', 'description' => 'Grands Chelems, Federer, Nadal, Djokovic', 'is_active' => true, 'sort_order' => 3]);
        SubCategory::create(['category_id' => $sport->id, 'name' => 'Formule 1', 'slug' => 'f1', 'description' => 'Grands Prix, pilotes et écuries légendaires', 'is_active' => true, 'sort_order' => 4]);
        SubCategory::create(['category_id' => $sport->id, 'name' => 'Rugby', 'slug' => 'rugby', 'description' => 'Coupe du Monde de Rugby, Six Nations, légendes', 'is_active' => true, 'sort_order' => 5]);
        SubCategory::create(['category_id' => $sport->id, 'name' => 'Athlétisme', 'slug' => 'athletisme', 'description' => 'Usain Bolt, records olympiques', 'is_active' => true, 'sort_order' => 6]);
        SubCategory::create(['category_id' => $sport->id, 'name' => 'Boxe et MMA', 'slug' => 'boxe-mma', 'description' => 'Ali, Tyson, McGregor, UFC', 'is_active' => true, 'sort_order' => 7]);
        SubCategory::create(['category_id' => $sport->id, 'name' => 'Cyclisme', 'slug' => 'cyclisme', 'description' => 'Tour de France, Merckx, Armstrong', 'is_active' => true, 'sort_order' => 8]);
        SubCategory::create(['category_id' => $sport->id, 'name' => 'Sports d\'hiver', 'slug' => 'sports-hiver', 'description' => 'Ski, snowboard, bobsleigh, JO hiver', 'is_active' => true, 'sort_order' => 9]);
        SubCategory::create(['category_id' => $sport->id, 'name' => 'Natation', 'slug' => 'natation', 'description' => 'Phelps, records olympiques', 'is_active' => true, 'sort_order' => 10]);

        // =========================================================
        // 3. MATH
        // =========================================================
        $math = Category::create([
            'name' => 'Math',
            'slug' => 'math',
            'description' => 'Défiez vos compétences mathématiques',
            'icon' => '📐',
            'color' => '#f59e0b',
            'is_active' => true,
            'sort_order' => 3,
        ]);

        SubCategory::create(['category_id' => $math->id, 'name' => 'Algèbre', 'slug' => 'algebre', 'description' => 'Équations, polynômes, factorisation', 'is_active' => true, 'sort_order' => 1]);
        SubCategory::create(['category_id' => $math->id, 'name' => 'Géométrie', 'slug' => 'geometrie', 'description' => 'Figures, théorèmes, Pythagore', 'is_active' => true, 'sort_order' => 2]);
        SubCategory::create(['category_id' => $math->id, 'name' => 'Calcul mental', 'slug' => 'calcul-mental', 'description' => 'Opérations rapides, astuces de calcul', 'is_active' => true, 'sort_order' => 3]);
        SubCategory::create(['category_id' => $math->id, 'name' => 'Statistiques', 'slug' => 'statistiques', 'description' => 'Probabilités, moyennes, graphiques', 'is_active' => true, 'sort_order' => 4]);
        SubCategory::create(['category_id' => $math->id, 'name' => 'Logique et Énigmes', 'slug' => 'logique-enigmes', 'description' => 'Problèmes de logique, suites, déductions', 'is_active' => true, 'sort_order' => 5]);
        SubCategory::create(['category_id' => $math->id, 'name' => 'Arithmétique', 'slug' => 'arithmetique', 'description' => 'Nombres, fractions, pourcentages', 'is_active' => true, 'sort_order' => 6]);
        SubCategory::create(['category_id' => $math->id, 'name' => 'Calcul différentiel', 'slug' => 'calcul-differentiel', 'description' => 'Dérivées, intégrales, limites', 'is_active' => true, 'sort_order' => 7]);
        SubCategory::create(['category_id' => $math->id, 'name' => 'Mathématiques financières', 'slug' => 'math-financieres', 'description' => 'Intérêts, annuités, taux d\'évolution', 'is_active' => true, 'sort_order' => 8]);

        // =========================================================
        // 4. WORD GAME
        // =========================================================
        $wordGame = Category::create([
            'name' => 'Word Game',
            'slug' => 'word-game',
            'description' => 'Jouez avec les mots et le vocabulaire',
            'icon' => '🔤',
            'color' => '#ef4444',
            'is_active' => true,
            'sort_order' => 4,
        ]);

        SubCategory::create(['category_id' => $wordGame->id, 'name' => 'Synonymes', 'slug' => 'synonymes', 'description' => 'Trouvez les mots de sens équivalent', 'is_active' => true, 'sort_order' => 1]);
        SubCategory::create(['category_id' => $wordGame->id, 'name' => 'Antonymes', 'slug' => 'antonymes', 'description' => 'Trouvez les mots de sens opposé', 'is_active' => true, 'sort_order' => 2]);
        SubCategory::create(['category_id' => $wordGame->id, 'name' => 'Orthographe', 'slug' => 'orthographe', 'description' => 'Ne faites plus de fautes !', 'is_active' => true, 'sort_order' => 3]);
        SubCategory::create(['category_id' => $wordGame->id, 'name' => 'Expressions', 'slug' => 'expressions', 'description' => 'Le sens des expressions populaires', 'is_active' => true, 'sort_order' => 4]);
        SubCategory::create(['category_id' => $wordGame->id, 'name' => 'Étymologie', 'slug' => 'etymologie', 'description' => 'L\'origine des mots', 'is_active' => true, 'sort_order' => 5]);
        SubCategory::create(['category_id' => $wordGame->id, 'name' => 'Anagrammes', 'slug' => 'anagrammes', 'description' => 'Remettez les lettres dans l\'ordre', 'is_active' => true, 'sort_order' => 6]);
        SubCategory::create(['category_id' => $wordGame->id, 'name' => 'Proverbes', 'slug' => 'proverbes', 'description' => 'Les dictons populaires', 'is_active' => true, 'sort_order' => 7]);
        SubCategory::create(['category_id' => $wordGame->id, 'name' => 'Anglicismes', 'slug' => 'anglicismes', 'description' => 'Mots empruntés à l\'anglais', 'is_active' => true, 'sort_order' => 8]);

        // =========================================================
        // 5. CINÉMA & TV
        // =========================================================
        $cinema = Category::create([
            'name' => 'Cinéma & TV',
            'slug' => 'cinema-tv',
            'description' => 'Films, séries, acteurs et réalisateurs',
            'icon' => '🎬',
            'color' => '#8b5cf6',
            'is_active' => true,
            'sort_order' => 5,
        ]);

        SubCategory::create(['category_id' => $cinema->id, 'name' => 'Films cultes', 'slug' => 'films-cultes', 'description' => 'Les chefs-d\'œuvre du 7ème art', 'is_active' => true, 'sort_order' => 1]);
        SubCategory::create(['category_id' => $cinema->id, 'name' => 'Acteurs célèbres', 'slug' => 'acteurs-celebres', 'description' => 'Stars du grand et petit écran', 'is_active' => true, 'sort_order' => 2]);
        SubCategory::create(['category_id' => $cinema->id, 'name' => 'Séries TV', 'slug' => 'series-tv', 'description' => 'Game of Thrones, Breaking Bad, The Crown', 'is_active' => true, 'sort_order' => 3]);
        SubCategory::create(['category_id' => $cinema->id, 'name' => 'Réalisateurs', 'slug' => 'realisateurs', 'description' => 'Scorsese, Spielberg, Nolan, Tarantino', 'is_active' => true, 'sort_order' => 4]);
        SubCategory::create(['category_id' => $cinema->id, 'name' => 'Oscars et récompenses', 'slug' => 'oscars', 'description' => 'Cérémonies et films primés', 'is_active' => true, 'sort_order' => 5]);
        SubCategory::create(['category_id' => $cinema->id, 'name' => 'Films d\'animation', 'slug' => 'films-animation', 'description' => 'Disney, Pixar, Studio Ghibli', 'is_active' => true, 'sort_order' => 6]);
        SubCategory::create(['category_id' => $cinema->id, 'name' => 'Cinéma français', 'slug' => 'cinema-francais', 'description' => 'Bienvenue chez les Ch\'tis, Intouchables, ...', 'is_active' => true, 'sort_order' => 7]);

        // =========================================================
        // 6. MUSIQUE
        // =========================================================
        $musique = Category::create([
            'name' => 'Musique',
            'slug' => 'musique',
            'description' => 'Artistes, chansons, instruments et genres',
            'icon' => '🎵',
            'color' => '#ec489a',
            'is_active' => true,
            'sort_order' => 6,
        ]);

        SubCategory::create(['category_id' => $musique->id, 'name' => 'Variété française', 'slug' => 'variete-francaise', 'description' => 'Gainsbourg, Piaf, Aznavour, Barbara', 'is_active' => true, 'sort_order' => 1]);
        SubCategory::create(['category_id' => $musique->id, 'name' => 'Rock', 'slug' => 'rock', 'description' => 'Queen, Led Zeppelin, Rolling Stones', 'is_active' => true, 'sort_order' => 2]);
        SubCategory::create(['category_id' => $musique->id, 'name' => 'Pop', 'slug' => 'pop', 'description' => 'Michael Jackson, Madonna, Britney', 'is_active' => true, 'sort_order' => 3]);
        SubCategory::create(['category_id' => $musique->id, 'name' => 'Rap & Hip-Hop', 'slug' => 'rap-hiphop', 'description' => 'Eminem, Tupac, NTM, Booba', 'is_active' => true, 'sort_order' => 4]);
        SubCategory::create(['category_id' => $musique->id, 'name' => 'Jazz & Blues', 'slug' => 'jazz-blues', 'description' => 'Miles Davis, Louis Armstrong, BB King', 'is_active' => true, 'sort_order' => 5]);
        SubCategory::create(['category_id' => $musique->id, 'name' => 'Classique', 'slug' => 'classique', 'description' => 'Mozart, Beethoven, Bach', 'is_active' => true, 'sort_order' => 6]);
        SubCategory::create(['category_id' => $musique->id, 'name' => 'Musique électronique', 'slug' => 'electronique', 'description' => 'Daft Punk, David Guetta, Jean-Michel Jarre', 'is_active' => true, 'sort_order' => 7]);

        // =========================================================
        // 7. TECHNOLOGIE
        // =========================================================
        $tech = Category::create([
            'name' => 'Technologie',
            'slug' => 'technologie',
            'description' => 'Informatique, IA, gadgets et innovations',
            'icon' => '💻',
            'color' => '#06b6d4',
            'is_active' => true,
            'sort_order' => 7,
        ]);

        SubCategory::create(['category_id' => $tech->id, 'name' => 'Intelligence Artificielle', 'slug' => 'ia', 'description' => 'IA générative, ChatGPT, machine learning', 'is_active' => true, 'sort_order' => 1]);
        SubCategory::create(['category_id' => $tech->id, 'name' => 'Programmation', 'slug' => 'programmation', 'description' => 'Langages, frameworks, algorithmes', 'is_active' => true, 'sort_order' => 2]);
        SubCategory::create(['category_id' => $tech->id, 'name' => 'Smartphones et gadgets', 'slug' => 'gadgets', 'description' => 'iPhone, Samsung, montres connectées', 'is_active' => true, 'sort_order' => 3]);
        SubCategory::create(['category_id' => $tech->id, 'name' => 'Internet et réseaux', 'slug' => 'internet', 'description' => 'Web, protocoles, cybersécurité', 'is_active' => true, 'sort_order' => 4]);
        SubCategory::create(['category_id' => $tech->id, 'name' => 'Jeux vidéo', 'slug' => 'jeux-video', 'description' => 'PlayStation, Nintendo, Xbox, jeu PC', 'is_active' => true, 'sort_order' => 5]);
        SubCategory::create(['category_id' => $tech->id, 'name' => 'Blockchain et Crypto', 'slug' => 'blockchain', 'description' => 'Bitcoin, Ethereum, NFT', 'is_active' => true, 'sort_order' => 6]);

        // =========================================================
        // 8. SCIENCES NATURELLES
        // =========================================================
        $nature = Category::create([
            'name' => 'Sciences Naturelles',
            'slug' => 'sciences-naturelles',
            'description' => 'Animaux, plantes, biologie, écologie',
            'icon' => '🐘',
            'color' => '#22c55e',
            'is_active' => true,
            'sort_order' => 8,
        ]);

        SubCategory::create(['category_id' => $nature->id, 'name' => 'Animaux', 'slug' => 'animaux', 'description' => 'Mammifères, oiseaux, reptiles, insectes', 'is_active' => true, 'sort_order' => 1]);
        SubCategory::create(['category_id' => $nature->id, 'name' => 'Botanique', 'slug' => 'botanique', 'description' => 'Plantes, arbres, fleurs', 'is_active' => true, 'sort_order' => 2]);
        SubCategory::create(['category_id' => $nature->id, 'name' => 'Océanographie', 'slug' => 'oceanographie', 'description' => 'Océans, poissons, mammifères marins', 'is_active' => true, 'sort_order' => 3]);
        SubCategory::create(['category_id' => $nature->id, 'name' => 'Écologie', 'slug' => 'ecologie', 'description' => 'Environnement, climat, développement durable', 'is_active' => true, 'sort_order' => 4]);
        SubCategory::create(['category_id' => $nature->id, 'name' => 'Dinosaures', 'slug' => 'dinosaures', 'description' => 'T-Rex, Tricératops, paléontologie', 'is_active' => true, 'sort_order' => 5]);
        SubCategory::create(['category_id' => $nature->id, 'name' => 'Biologie humaine', 'slug' => 'biologie-humaine', 'description' => 'Corps humain, organes, santé', 'is_active' => true, 'sort_order' => 6]);

        // =========================================================
        // 9. CUISINE
        // =========================================================
        $cuisine = Category::create([
            'name' => 'Cuisine et Gastronomie',
            'slug' => 'cuisine',
            'description' => 'Recettes, plats, chefs, vins',
            'icon' => '🍳',
            'color' => '#f97316',
            'is_active' => true,
            'sort_order' => 9,
        ]);

        SubCategory::create(['category_id' => $cuisine->id, 'name' => 'Cuisine française', 'slug' => 'cuisine-francaise', 'description' => 'Boeuf bourguignon, ratatouille, escargots', 'is_active' => true, 'sort_order' => 1]);
        SubCategory::create(['category_id' => $cuisine->id, 'name' => 'Cuisine italienne', 'slug' => 'cuisine-italienne', 'description' => 'Pizza, pâtes, tiramisu', 'is_active' => true, 'sort_order' => 2]);
        SubCategory::create(['category_id' => $cuisine->id, 'name' => 'Pâtisserie', 'slug' => 'patisserie', 'description' => 'Gâteaux, tartes, chocolat', 'is_active' => true, 'sort_order' => 3]);
        SubCategory::create(['category_id' => $cuisine->id, 'name' => 'Vins et fromages', 'slug' => 'vins-fromages', 'description' => 'Terroir, AOC, dégustation', 'is_active' => true, 'sort_order' => 4]);
        SubCategory::create(['category_id' => $cuisine->id, 'name' => 'Chefs célèbres', 'slug' => 'chefs', 'description' => 'Bocuse, Ducasse, Michalak', 'is_active' => true, 'sort_order' => 5]);

        // =========================================================
        // 10. GÉOGRAPHIE (spécifique pour plus de détails)
        // =========================================================
        $geo = Category::create([
            'name' => 'Géographie Détaillée',
            'slug' => 'geographie-detaillee',
            'description' => 'Drapeaux, capitales, monuments',
            'icon' => '🗺️',
            'color' => '#3b82f6',
            'is_active' => true,
            'sort_order' => 10,
        ]);

        SubCategory::create(['category_id' => $geo->id, 'name' => 'Capitales du monde', 'slug' => 'capitales', 'description' => 'Toutes les capitales du globe', 'is_active' => true, 'sort_order' => 1]);
        SubCategory::create(['category_id' => $geo->id, 'name' => 'Drapeaux', 'slug' => 'drapeaux', 'description' => 'Reconnaître les drapeaux du monde', 'is_active' => true, 'sort_order' => 2]);
        SubCategory::create(['category_id' => $geo->id, 'name' => 'Monuments célèbres', 'slug' => 'monuments', 'description' => 'Tour Eiffel, Pyramides, Taj Mahal', 'is_active' => true, 'sort_order' => 3]);
        SubCategory::create(['category_id' => $geo->id, 'name' => 'Montagnes et volcans', 'slug' => 'montagnes', 'description' => 'Everest, Kilimandjaro, Vésuve', 'is_active' => true, 'sort_order' => 4]);
        SubCategory::create(['category_id' => $geo->id, 'name' => 'Fleuves et océans', 'slug' => 'fleuves', 'description' => 'Amazone, Nil, Mississippi', 'is_active' => true, 'sort_order' => 5]);
    }
}
