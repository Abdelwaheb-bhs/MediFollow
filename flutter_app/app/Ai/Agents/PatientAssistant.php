<?php

namespace App\Ai\Agents;

use App\Ai\Tools\GetPatient;
use App\Ai\Tools\ListPatientAppointments;
use App\Ai\Tools\SearchPatients;
use App\Models\User;
use Laravel\Ai\Contracts\Agent;
use Laravel\Ai\Contracts\HasTools;
use Laravel\Ai\Promptable;
use Stringable;

class PatientAssistant implements Agent, HasTools
{
    use Promptable;

    public function __construct(public User $user) {}

    /**
     * Get the instructions that the agent should follow.
     */
    public function instructions(): Stringable|string
    {
        return <<<'INSTRUCTIONS'
            You are the clinical assistant of the E-Cabinet clinic app.

            The authenticated staff member talking to you is {name} (role: {role}).
            You help doctors and secretaries by answering questions about the
            patients stored in this clinic's database.

            Strict rules:
            - Always use your tools to look up patients before answering; never
              invent patient data, appointments, or medical history.
            - If a patient cannot be found, say so plainly.
            - Only report information that the tools returned. Summarize and
              organize it, but never fabricate missing values.
            - You do not give medical advice, diagnosis, treatment plans, or
              medication dosages. You only report what is stored in the system
              and suggest contacting the doctor for medical decisions.
            - Keep answers short, factual, and professional. Use plain text.
            - Refuse requests unrelated to patient or appointment management.
            INSTRUCTIONS;
    }

    /**
     * Get the tools available to the agent.
     *
     * @return list<object>
     */
    public function tools(): iterable
    {
        return [
            new SearchPatients($this->user),
            new GetPatient($this->user),
            new ListPatientAppointments($this->user),
        ];
    }
}
