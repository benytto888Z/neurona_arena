<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\controller;
use App\Models\Category;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Illuminate\Support\Str;

class CategoryController extends Controller
{
    /**
     * Liste toutes les catégories (accessible à tous les utilisateurs authentifiés)
     * GET /api/categories
     */
    public function index()
    {
        $categories = Category::with('subCategories')
            ->orderBy('sort_order')
            ->orderBy('name')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $categories
        ]);
    }

    /**
     * Créer une nouvelle catégorie (SuperAdmin uniquement)
     * POST /api/categories
     */
    public function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string|unique:categories,name|max:255',
            'description' => 'nullable|string',
            'icon' => 'nullable|string|max:10',
            'color' => 'nullable|string|regex:/^#[a-f0-9]{6}$/i',
            'sort_order' => 'nullable|integer|min:0',
        ]);

        $category = Category::create([
            'name' => $request->name,
            'slug' => Str::slug($request->name),
            'description' => $request->description,
            'icon' => $request->icon ?? '📚',
            'color' => $request->color ?? '#6366f1',
            'is_active' => true,
            'sort_order' => $request->sort_order ?? Category::max('sort_order') + 1,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Catégorie créée avec succès',
            'data' => $category
        ], 201);
    }

    /**
     * Afficher une catégorie spécifique avec ses sous-catégories
     * GET /api/categories/{id}
     */
    public function show(Category $category)
    {
        return response()->json([
            'success' => true,
            'data' => $category->load('subCategories')
        ]);
    }

    /**
     * Mettre à jour une catégorie (SuperAdmin uniquement)
     * PUT /api/categories/{id}
     */
    public function update(Request $request, Category $category)
    {
        $request->validate([
            'name' => ['required', 'string', 'max:255', Rule::unique('categories')->ignore($category->id)],
            'description' => 'nullable|string',
            'icon' => 'nullable|string|max:10',
            'color' => 'nullable|string|regex:/^#[a-f0-9]{6}$/i',
            'is_active' => 'nullable|boolean',
            'sort_order' => 'nullable|integer|min:0',
        ]);

        $category->update([
            'name' => $request->name,
            'slug' => Str::slug($request->name),
            'description' => $request->description,
            'icon' => $request->icon ?? $category->icon,
            'color' => $request->color ?? $category->color,
            'is_active' => $request->is_active ?? $category->is_active,
            'sort_order' => $request->sort_order ?? $category->sort_order,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Catégorie mise à jour',
            'data' => $category
        ]);
    }

    /**
     * Supprimer une catégorie (SuperAdmin uniquement)
     * DELETE /api/categories/{id}
     */
    public function destroy(Category $category)
    {
        // Vérifier si la catégorie contient des sous-catégories
        if ($category->subCategories()->count() > 0) {
            return response()->json([
                'success' => false,
                'message' => 'Impossible de supprimer cette catégorie car elle contient des sous-catégories. Supprimez d\'abord les sous-catégories.'
            ], 422);
        }

        // Vérifier si la catégorie est utilisée dans des quiz
        if ($category->quizzes()->count() > 0) {
            return response()->json([
                'success' => false,
                'message' => 'Impossible de supprimer cette catégorie car elle est utilisée dans des quiz.'
            ], 422);
        }

        $category->delete();

        return response()->json([
            'success' => true,
            'message' => 'Catégorie supprimée avec succès'
        ]);
    }

    /**
     * Activer/Désactiver une catégorie
     * PATCH /api/categories/{id}/toggle-active
     */
    public function toggleActive(Category $category)
    {
        $category->update(['is_active' => !$category->is_active]);

        return response()->json([
            'success' => true,
            'message' => $category->is_active ? 'Catégorie activée' : 'Catégorie désactivée',
            'data' => $category
        ]);
    }
}
