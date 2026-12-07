<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Patient;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class PatientController extends Controller
{
    public function index()
    {
        $products = Patient::all();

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
            'birthDate' => 'required',
            'email' => 'required',
            'phone' => 'required',

        ]);

        $product = Patient::create($validatedData);

        return response()->json($product, 201);
    }

    public function show($id)
    {
        $product = Patient::findOrFail($id);

        return response()->json($product);
    }

    public function update(Request $request, $id)
    {
        $validatedData = $request->validate([
            'firstName' => 'required|max:255',
            'lastName' => 'required|max:255',
            'sex' => 'required|max:255',
            'groupS' => 'nullable',
            'address' => 'required|max:255',
            'civilization' => 'required|max:255',
            'birthDate' => 'required',
            'email' => 'required',
            'phone' => 'required',

        ]);

        DB::beginTransaction();
        try {

            $lockedPatient = Patient::where('id', $id)->lockForUpdate()->first();

            if (! $lockedPatient) {
                return response()->json(['error' => 'Patient not found.'], 404);
            }

            $lockedPatient->update($validatedData);

            DB::commit();

            return response()->json(['message' => 'Patient updated successfully.', 'patient' => $lockedPatient], 200);
        } catch (\Exception $e) {

            DB::rollBack();

            return response()->json(['error' => 'An error occurred: '.$e->getMessage()], 500);
        }
    }

    public function destroy($id)
    {
        DB::beginTransaction();
        try {

            $lockedPatient = Patient::where('id', $id)->lockForUpdate()->first();

            if (! $lockedPatient) {
                return response()->json(['error' => 'Patient not found.'], 404);
            }

            $lockedPatient->delete();

            DB::commit();

            return response()->json(['message' => 'Patient deleted successfully.'], 200);
        } catch (\Exception $e) {

            DB::rollBack();

            return response()->json(['error' => 'An error occurred: '.$e->getMessage()], 500);
        }
    }
}
