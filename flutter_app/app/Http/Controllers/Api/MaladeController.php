<?php

namespace App\Http\Controllers\Api;
use App\Models\Malade;
use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class MaladeController extends Controller
{
    public function index()
    {
        $products = Malade::all();
        return response()->json($products);
    }

    public function store(Request $request)
    {
        $validatedData = $request->validate([
            'firstName' => 'required|max:255',
            'lastName' => 'required|max:255',
            'sex' => 'required|max:255',
            'groupS' => 'nullable',
            'address' => 'required|max:255',
            'civilization' => 'required|max:255',
            'email' => 'required',
            'phone' => 'required',
            
        ]);

        $product = Malade::create($validatedData);
        return response()->json($product, 201);
    }

    public function show($id)
    {
        $product = Malade::findOrFail($id);
        return response()->json($product);
    }

    public function update(Request $request, $id)
    {
        $product = Malade::findOrFail($id);

        $validatedData = $request->validate([
            'firstName' => 'required|max:255',
            'lastName' => 'required|max:255',
            'sex' => 'required|max:255',
            'groupS' => 'nullable',
            'address' => 'required|max:255',
            'civilization' => 'required|max:255',
            'email' => 'required',
            'phone' => 'required',
            
        ]);

        $product->update($validatedData);
        return response()->json($product);
    }

    public function destroy($id)
    {
        $product = Malade::findOrFail($id);
        $product->delete();
        return response()->json(null, 204);
    }
}