<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\controller;
use App\Models\Category;
use App\Models\SubCategory;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Illuminate\Support\Str;

class SubCategoryController extends Controller
{
    /**
     * Liste toutes les sous-catégories (avec leur catégorie parente)
     * GET /api/sub-categories
     */
    public function index()
    {
        $subCategories = SubCategory::with('category')
            ->orderBy('sort_order')
            ->orderBy('name')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $subCategories
        ]);
    }

    /**
     * Créer une sous-catégorie (SuperAdmin uniquement)
     * POST /api/sub-categories
     */
    public function store(Request $request)
    {
        $request->validate([
            'category_id' => 'required|exists:categories,id',
            'name' => 'required|string|max:255|unique:sub_categories,name',
            'description' => 'nullable|string',
            'sort_order' => 'nullable|integer|min:0',
        ]);

        // Vérifier que la catégorie parente existe et est active
        $category = Category::findOrFail($request->category_id);

        $subCategory = SubCategory::create([
            'category_id' => $request->category_id,
            'name' => $request->name,
            'slug' => Str::slug($request->name),
            'description' => $request->description,
            'is_active' => true,
            'sort_order' => $request->sort_order ?? SubCategory::where('category_id', $request->category_id)->max('sort_order') + 1,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Sous-catégorie créée avec succès',
            'data' => $subCategory->load('category')
        ], 201);
    }

    /**
     * Afficher une sous-catégorie spécifique
     * GET /api/sub-categories/{id}
     */
    public function show(SubCategory $subCategory)
    {
        return response()->json([
            'success' => true,
            'data' => $subCategory->load('category')
        ]);
    }

    /**
     * Mettre à jour une sous-catégorie (SuperAdmin uniquement)
     * PUT /api/sub-categories/{id}
     */
    public function update(Request $request, SubCategory $subCategory)
    {
        $request->validate([
            'category_id' => 'sometimes|required|exists:categories,id',
            'name' => ['sometimes', 'required', 'string', 'max:255', Rule::unique('sub_categories')->ignore($subCategory->id)],
            'description' => 'nullable|string',
            'is_active' => 'nullable|boolean',
            'sort_order' => 'nullable|integer|min:0',
        ]);

        if ($request->has('name')) {
            $subCategory->slug = Str::slug($request->name);
        }

        $subCategory->update($request->only([
            'category_id', 'name', 'description', 'is_active', 'sort_order'
        ]));

        return response()->json([
            'success' => true,
            'message' => 'Sous-catégorie mise à jour',
            'data' => $subCategory->load('category')
        ]);
    }

    /**
     * Supprimer une sous-catégorie (SuperAdmin uniquement)
     * DELETE /api/sub-categories/{id}
     */
    public function destroy(SubCategory $subCategory)
    {
        // Vérifier si la sous-catégorie est utilisée dans des quiz
        if ($subCategory->quizzes()->count() > 0) {
            return response()->json([
                'success' => false,
                'message' => 'Impossible de supprimer cette sous-catégorie car elle est utilisée dans des quiz.'
            ], 422);
        }

        $subCategory->delete();

        return response()->json([
            'success' => true,
            'message' => 'Sous-catégorie supprimée avec succès'
        ]);
    }

    /**
     * Lister les sous-catégories d'une catégorie spécifique
     * GET /api/categories/{categoryId}/sub-categories
     */
    public function getByCategory($categoryId)
    {
        $category = Category::findOrFail($categoryId);

        $subCategories = $category->subCategories()
            ->orderBy('sort_order')
            ->orderBy('name')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $subCategories,
            'meta' => [
                'category' => $category->only(['id', 'name', 'icon', 'color'])
            ]
        ]);
    }

    /**
     * Activer/Désactiver une sous-catégorie
     * PATCH /api/sub-categories/{id}/toggle-active
     */
    public function toggleActive(SubCategory $subCategory)
    {
        $subCategory->update(['is_active' => !$subCategory->is_active]);

        return response()->json([
            'success' => true,
            'message' => $subCategory->is_active ? 'Sous-catégorie activée' : 'Sous-catégorie désactivée',
            'data' => $subCategory
        ]);
    }
}
