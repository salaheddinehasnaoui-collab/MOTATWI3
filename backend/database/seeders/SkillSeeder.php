<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Skill;

class SkillSeeder extends Seeder
{
    public function run(): void
    {
        $skills = [
            ['Communication', 'التواصل', 'Communication'],
            ['Travail en équipe', 'العمل الجماعي', 'Teamwork'],
            ['Leadership', 'القيادة', 'Leadership'],
            ['Organisation', 'التنظيم', 'Organization'],
            ['Informatique', 'المعلوميات', 'IT skills'],
            ['Photographie', 'التصوير', 'Photography'],
            ['Premiers secours', 'الإسعافات الأولية', 'First aid'],
            ['Enseignement', 'التدريس', 'Teaching'],
            ['Traduction', 'الترجمة', 'Translation'],
            ['Design graphique', 'التصميم الغرافيكي', 'Graphic design'],
            ['Gestion de projet', 'تدبير المشاريع', 'Project management'],
            ['Réseaux sociaux', 'مواقع التواصل الاجتماعي', 'Social media'],
        ];

        foreach ($skills as $skill) {
            Skill::updateOrCreate(
                ['nom_fr' => $skill[0]],
                [
                    'nom_ar' => $skill[1],
                    'nom_en' => $skill[2],
                ]
            );
        }
    }
}