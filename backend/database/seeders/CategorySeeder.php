<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Category;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            ['Environnement', 'البيئة', 'Environment', 'Protection de la nature', 'حماية الطبيعة', 'Nature protection', 'eco'],
            ['Éducation', 'التعليم', 'Education', 'Soutien scolaire et formation', 'الدعم المدرسي والتكوين', 'School support and training', 'book'],
            ['Santé', 'الصحة', 'Health', 'Sensibilisation et aide sanitaire', 'التوعية والمساعدة الصحية', 'Health awareness and support', 'heart-pulse'],
            ['Solidarité', 'التضامن', 'Solidarity', 'Aide aux personnes dans le besoin', 'مساعدة المحتاجين', 'Helping people in need', 'hand-heart'],
            ['Sport', 'الرياضة', 'Sports', 'Activités et événements sportifs', 'الأنشطة والتظاهرات الرياضية', 'Sports activities and events', 'trophy'],
            ['Culture', 'الثقافة', 'Culture', 'Activités culturelles et artistiques', 'الأنشطة الثقافية والفنية', 'Cultural and artistic activities', 'palette'],
            ['Protection animale', 'حماية الحيوانات', 'Animal welfare', 'Protection et aide aux animaux', 'حماية الحيوانات ومساعدتها', 'Animal protection and support', 'paw-print'],
            ['Aide alimentaire', 'المساعدة الغذائية', 'Food assistance', 'Collecte et distribution alimentaire', 'جمع وتوزيع المواد الغذائية', 'Food collection and distribution', 'utensils'],
        ];

        foreach ($categories as $category) {
            Category::updateOrCreate(
                ['nom_fr' => $category[0]],
                [
                    'nom_ar' => $category[1],
                    'nom_en' => $category[2],
                    'description_fr' => $category[3],
                    'description_ar' => $category[4],
                    'description_en' => $category[5],
                    'icon' => $category[6],
                ]
            );
        }
    }
}