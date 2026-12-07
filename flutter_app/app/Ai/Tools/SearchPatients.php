<?php

namespace App\Ai\Tools;

use App\Models\Malade;
use App\Models\User;
use Illuminate\Contracts\JsonSchema\JsonSchema;
use Laravel\Ai\Contracts\Tool;
use Laravel\Ai\Tools\Request;
use Stringable;

class SearchPatients implements Tool
{
    public function __construct(private User $user) {}

    /**
     * Explicit tool name exposed to the model.
     */
    public function name(): string
    {
        return 'search_patients';
    }

    public function description(): Stringable|string
    {
        return 'Search the clinic patients by name, email or phone. Returns up to 10 matching patients with their id and basic details. Use this first to find a patient id.';
    }

    public function schema(JsonSchema $schema): array
    {
        return [
            'query' => $schema->string()->required(),
        ];
    }

    public function handle(Request $request): Stringable|string
    {
        $validated = $request->validate([
            'query' => 'required|string|min:2|max:255',
        ]);

        $term = '%'.str_replace('%', '\%', $validated['query']).'%';

        $patients = Malade::query()
            ->where(function ($query) use ($term) {
                $query->where('firstName', 'like', $term)
                    ->orWhere('lastName', 'like', $term)
                    ->orWhere('email', 'like', $term)
                    ->orWhere('phone', 'like', $term);
            })
            ->orderBy('lastName')
            ->limit(10)
            ->get([
                'id', 'firstName', 'lastName', 'sex',
                'groupS', 'email', 'phone',
            ]);

        if ($patients->isEmpty()) {
            return 'No patients matched "'.$validated['query'].'".';
        }

        return $patients->toJson();
    }
}
