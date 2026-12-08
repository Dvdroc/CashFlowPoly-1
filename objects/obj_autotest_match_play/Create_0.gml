if (room != RoomAutotestMatch) {
    instance_destroy();
    exit;
}

if (variable_global_exists("autotest_enabled") && !global.autotest_enabled) {
    instance_destroy();
    exit;
}

scr_autotest_match_play_run();
