<?php

namespace Database\Seeders;

use App\Models\Activity;
use App\Models\Application;
use App\Models\Association;
use App\Models\AssociationMember;
use App\Models\Category;
use App\Models\City;
use App\Models\Conversation;
use App\Models\ConversationParticipant;
use App\Models\Favorite;
use App\Models\Message;
use App\Models\Skill;
use App\Models\User;
use App\Models\VolunteerProfile;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class DemoAccountsSeeder extends Seeder
{
    public function run(): void
    {
        DB::transaction(function () {

            // Données de base
            $city = City::first();
            $categories = Category::all();
            $skills = Skill::all();

            if (! $city) {
                $this->command->warn('Aucune ville trouvée. Vérifiez CitySeeder.');

                return;
            }

            // ==========================================
            // 1. COMPTE BÉNÉVOLE
            // ==========================================

            $volunteer = User::updateOrCreate(
                ['email' => 'demo.volunteer@motatwi3.ma'],
                [
                    'nom' => 'El Amrani',
                    'prenom' => 'Youssef',
                    'telephone' => '0612345678',
                    'password' => 'Volunteer123',
                    'role' => 'volunteer',
                    'langue' => 'fr',
                    'photo' => null,
                    'is_active' => true,
                ]
            );

            VolunteerProfile::updateOrCreate(
                ['user_id' => $volunteer->id],
                [
                    'city_id' => $city->id,
                    'date_naissance' => '2004-05-15',
                    'bio' => 'Jeune bénévole motivé, passionné par le travail associatif, la solidarité et la protection de l’environnement. Je souhaite participer à des actions positives pour ma communauté.',
                    'disponibilite' => 'Week-end et vacances',
                ]
            );

            // Compétences du bénévole
            foreach ($skills->take(5) as $index => $skill) {
                $niveau = match ($index % 3) {
                    0 => 'advanced',
                    1 => 'intermediate',
                    default => 'beginner',
                };

                $volunteer->skills()->syncWithoutDetaching([
                    $skill->id => ['niveau' => $niveau],
                ]);
            }

            // ==========================================
            // 2. COMPTE ASSOCIATION
            // ==========================================

            $associationUser = User::updateOrCreate(
                ['email' => 'demo.association@motatwi3.ma'],
                [
                    'nom' => 'Bennani',
                    'prenom' => 'Sara',
                    'telephone' => '0623456789',
                    'password' => 'Association123',
                    'role' => 'association',
                    'langue' => 'fr',
                    'photo' => null,
                    'is_active' => true,
                ]
            );

            $association = Association::updateOrCreate(
                ['email' => 'contact@espoir-maroc.ma'],
                [
                    'nom' => 'Association Espoir Maroc',
                    'description' => 'Association à but non lucratif engagée dans le développement humain, l’éducation, la solidarité sociale et la protection de l’environnement au Maroc. Notre mission est de mobiliser les citoyens et les bénévoles autour d’initiatives solidaires.',
                    'telephone' => '0536123456',
                    'adresse' => $city->nom_fr ?? $city->nom ?? 'Maroc',
                    'city_id' => $city->id,
                    'logo' => null,
                    'document_verification' => null,
                    'statut_verification' => 'verified',
                ]
            );

            // Responsable de l'association
            AssociationMember::updateOrCreate(
                [
                    'association_id' => $association->id,
                    'user_id' => $associationUser->id,
                ],
                [
                    'role' => 'owner',
                ]
            );

            // ==========================================
            // 3. ACTIVITÉS DE L'ASSOCIATION
            // ==========================================

            $activitiesData = [
                [
                    'titre' => 'Nettoyage et protection des plages',
                    'description' => 'Rejoignez notre équipe de bénévoles pour une journée de nettoyage des plages. Cette initiative vise à protéger notre environnement marin, sensibiliser les citoyens et préserver la beauté de notre littoral.',
                    'adresse' => 'Plage principale',
                    'nombre_places' => 25,
                    'days' => 10,
                    'category_index' => 0,
                ],
                [
                    'titre' => 'Distribution de paniers alimentaires',
                    'description' => 'Participez à une action solidaire pour aider les familles en situation difficile. Les bénévoles participeront à la préparation et à la distribution de paniers alimentaires.',
                    'adresse' => 'Centre de solidarité',
                    'nombre_places' => 20,
                    'days' => 15,
                    'category_index' => 1,
                ],
                [
                    'titre' => 'Soutien scolaire pour les enfants',
                    'description' => 'Nous recherchons des bénévoles motivés pour accompagner les enfants dans leurs apprentissages, organiser des activités éducatives et partager leurs connaissances.',
                    'adresse' => 'Centre éducatif',
                    'nombre_places' => 15,
                    'days' => 20,
                    'category_index' => 2,
                ],
            ];

            $activities = [];

            foreach ($activitiesData as $index => $data) {
                $start = now()->addDays($data['days'])->setTime(9, 0);
                $end = (clone $start)->setTime(13, 0);

                $category = $categories->get($data['category_index']);

                $activity = Activity::updateOrCreate(
                    [
                        'association_id' => $association->id,
                        'titre' => $data['titre'],
                    ],
                    [
                        'category_id' => $category?->id,
                        'city_id' => $city->id,
                        'description' => $data['description'],
                        'image' => null,
                        'adresse' => $data['adresse'],
                        'latitude' => null,
                        'longitude' => null,
                        'date_debut' => $start,
                        'date_fin' => $end,
                        'date_limite' => (clone $start)->subDays(2),
                        'nombre_places' => $data['nombre_places'],
                        'statut' => 'published',
                    ]
                );

                $activities[] = $activity;
            }

            // ==========================================
            // 4. CANDIDATURES DU BÉNÉVOLE
            // ==========================================

            if (isset($activities[0])) {
                Application::updateOrCreate(
                    [
                        'activity_id' => $activities[0]->id,
                        'volunteer_id' => $volunteer->id,
                    ],
                    [
                        'statut' => 'accepted',
                        'date_candidature' => now()->subDays(2),
                        'message' => 'Je souhaite participer à cette initiative écologique et contribuer à la protection de notre environnement.',
                    ]
                );
            }

            if (isset($activities[1])) {
                Application::updateOrCreate(
                    [
                        'activity_id' => $activities[1]->id,
                        'volunteer_id' => $volunteer->id,
                    ],
                    [
                        'statut' => 'pending',
                        'date_candidature' => now()->subDay(),
                        'message' => 'Je suis disponible pour participer à cette action solidaire.',
                    ]
                );
            }

            // ==========================================
            // 5. FAVORIS DU BÉNÉVOLE
            // ==========================================

            foreach ($activities as $activity) {
                Favorite::updateOrCreate(
                    [
                        'volunteer_id' => $volunteer->id,
                        'activity_id' => $activity->id,
                    ],
                    []
                );
            }

            // ==========================================
            // 6. CONVERSATION DE DÉMONSTRATION
            // ==========================================

            $conversation = Conversation::query()
                ->whereHas('participants', function ($query) use ($volunteer) {
                    $query->where('user_id', $volunteer->id);
                })
                ->whereHas('participants', function ($query) use ($associationUser) {
                    $query->where('user_id', $associationUser->id);
                })
                ->withCount('participants')
                ->get()
                ->first(
                    fn (Conversation $candidate): bool => $candidate->participants_count === 2
                );

            if (! $conversation) {
                $conversation = Conversation::create();
            }

            ConversationParticipant::firstOrCreate(
                [
                    'conversation_id' => $conversation->id,
                    'user_id' => $volunteer->id,
                ],
                ['joined_at' => now()]
            );

            ConversationParticipant::firstOrCreate(
                [
                    'conversation_id' => $conversation->id,
                    'user_id' => $associationUser->id,
                ],
                ['joined_at' => now()]
            );

            $demoMessages = [
                [
                    'sender_id' => $volunteer->id,
                    'contenu' => 'Bonjour Sara, j’ai vu votre activité de nettoyage des plages et je serais ravi d’y participer. Est-ce qu’il reste une place ?',
                ],
                [
                    'sender_id' => $associationUser->id,
                    'contenu' => 'Bonjour Youssef, merci pour votre intérêt ! Il reste des places. Nous serons heureux de vous accueillir samedi matin.',
                ],
                [
                    'sender_id' => $volunteer->id,
                    'contenu' => 'Parfait, je suis disponible. Faut-il apporter du matériel ou prévoir quelque chose en particulier ?',
                ],
                [
                    'sender_id' => $associationUser->id,
                    'contenu' => 'Nous fournirons les gants et les sacs. Pensez simplement à porter des chaussures confortables et à prendre une bouteille d’eau.',
                ],
                [
                    'sender_id' => $volunteer->id,
                    'contenu' => 'Merci pour les précisions. Je serai au point de rendez-vous à 8 h 45. À samedi !',
                ],
                [
                    'sender_id' => $associationUser->id,
                    'contenu' => 'Très bien, nous vous attendrons à l’entrée principale de la plage. À samedi et encore merci pour votre aide !',
                ],
            ];

            foreach ($demoMessages as $demoMessage) {
                Message::firstOrCreate(
                    [
                        'conversation_id' => $conversation->id,
                        'sender_id' => $demoMessage['sender_id'],
                        'contenu' => $demoMessage['contenu'],
                    ]
                );
            }

            $this->command->info('Comptes de démonstration créés avec succès !');
        });
    }
}
