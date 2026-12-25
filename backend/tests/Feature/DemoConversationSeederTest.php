<?php

namespace Tests\Feature;

use App\Models\Conversation;
use App\Models\Message;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Database\Seeders\DemoAccountsSeeder;
use Illuminate\Foundation\Testing\LazilyRefreshDatabase;
use Tests\TestCase;

class DemoConversationSeederTest extends TestCase
{
    use LazilyRefreshDatabase;

    public function test_demo_conversation_is_idempotent_and_visible_to_both_accounts(): void
    {
        $this->seed(DatabaseSeeder::class);

        $volunteer = User::where('email', 'demo.volunteer@motatwi3.ma')->firstOrFail();
        $association = User::where('email', 'demo.association@motatwi3.ma')->firstOrFail();

        $conversation = Conversation::query()
            ->whereHas('participants', fn ($query) => $query->where('user_id', $volunteer->id))
            ->whereHas('participants', fn ($query) => $query->where('user_id', $association->id))
            ->withCount('participants')
            ->get()
            ->first(fn (Conversation $candidate): bool => $candidate->participants_count === 2);

        $this->assertNotNull($conversation);

        $messageCount = Message::where('conversation_id', $conversation->id)->count();
        $this->assertSame(6, $messageCount);
        $this->assertEqualsCanonicalizing(
            [$volunteer->id, $association->id],
            Message::where('conversation_id', $conversation->id)
                ->distinct()
                ->pluck('sender_id')
                ->all()
        );

        $this->artisan('db:seed', [
            '--class' => DemoAccountsSeeder::class,
            '--no-interaction' => true,
        ])->assertSuccessful();

        $this->assertSame(
            $messageCount,
            Message::where('conversation_id', $conversation->id)->count()
        );
        $this->assertSame(1, Conversation::query()
            ->whereHas('participants', fn ($query) => $query->where('user_id', $volunteer->id))
            ->whereHas('participants', fn ($query) => $query->where('user_id', $association->id))
            ->withCount('participants')
            ->get()
            ->filter(fn (Conversation $candidate): bool => $candidate->participants_count === 2)
            ->count());

        foreach ([$volunteer, $association] as $user) {
            $response = $this->actingAs($user)->getJson('/api/conversations');
            $response->assertOk();
            $response->assertJsonPath('conversations.data.0.id', $conversation->id);

            $this->actingAs($user)
                ->getJson("/api/conversations/{$conversation->id}/messages")
                ->assertOk()
                ->assertJsonCount(6, 'messages.data');
        }
    }
}
