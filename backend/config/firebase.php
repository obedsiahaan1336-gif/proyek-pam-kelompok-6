<?php

return [
    /*
    | ID project Firebase (Firebase Console > Project settings > Project ID).
    | Dipakai untuk memeriksa klaim "aud" dan "iss" pada Firebase ID Token.
    */
    'project_id' => env('FIREBASE_PROJECT_ID'),

    /*
    | Akun dokter/admin hasil seeder memakai firebase_uid placeholder "dummy-*"
    | dan baru ditautkan ke akun Firebase asli saat login pertama (dicocokkan
    | lewat email). Secara default hanya email yang sudah terverifikasi yang
    | boleh menautkan. Set true HANYA di lokal untuk demo (akun buatan Firebase
    | Console berstatus email belum terverifikasi). Jangan aktifkan di server publik.
    */
    'link_unverified_email' => env('FIREBASE_LINK_UNVERIFIED_EMAIL', false),
];