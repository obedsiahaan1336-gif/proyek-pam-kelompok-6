<?php

return [
    /*
    |----------------------------------------------------------------------
    | Dev auth sementara (BUKAN Firebase Auth)
    |----------------------------------------------------------------------
    | Selama google-services.json / kredensial Firebase kelompok belum ada,
    | endpoint yang butuh login dapat diuji lokal dengan header
    | "X-Dev-User-Id: <id user dummy>" HANYA bila DEV_AUTH_ENABLED=true.
    | Default false. Wajib dimatikan/dihapus begitu Firebase Auth (F01)
    | terpasang. Jangan pernah aktifkan di server publik.
    */
    'auth_enabled' => env('DEV_AUTH_ENABLED', false),
];
