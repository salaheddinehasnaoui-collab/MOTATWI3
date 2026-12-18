
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('association_members', function (Blueprint $table) {
            $table->id();

            $table->foreignId('association_id')
                ->constrained('associations')
                ->cascadeOnDelete();

            $table->foreignId('user_id')
                ->constrained('users')
                ->cascadeOnDelete();

            $table->enum('role', [
                'owner',
                'manager'
            ])->default('manager');

            $table->timestamps();

            $table->unique(['association_id', 'user_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('association_members');
    }
};
