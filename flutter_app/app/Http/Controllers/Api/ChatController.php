<?php

namespace App\Http\Controllers\Api;

use App\Ai\Agents\PatientAssistant;
use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Laravel\Ai\Messages\Message;

class ChatController extends Controller
{
    /**
     * Answer doctor/secretary questions about patients via the NVIDIA NIM model.
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'message' => 'required|string|min:2|max:4000',
            'history' => 'nullable|array|max:20',
            'history.*.role' => 'required|in:user,assistant',
            'history.*.content' => 'required|string|max:4000',
            'patient_id' => 'nullable|integer|exists:malades,id',
        ]);

        $user = $request->user();

        $agent = PatientAssistant::make(user: $user);

        $history = collect($validated['history'] ?? [])
            ->map(fn (array $item) => new Message($item['role'], $item['content']))
            ->all();

        if ($history !== []) {
            $agent = $agent->withMessages($history);
        }

        $prompt = (string) $validated['message'];

        // When a patient is selected in the UI, tell the assistant who is being discussed.
        if (! empty($validated['patient_id'])) {
            $prompt = '[The staff member has selected patient #'.$validated['patient_id'].' in the app. Questions likely refer to this patient.] '.$prompt;
        }

        try {
            $response = $agent->prompt(
                $prompt,
                provider: config('ai.default'),
                timeout: 120,
            );
        } catch (\Throwable $exception) {
            report($exception);

            return response()->json([
                'message' => 'The AI assistant is unavailable right now. Please try again later.',
            ], 503);
        }

        return response()->json([
            'reply' => (string) $response,
        ]);
    }
}
