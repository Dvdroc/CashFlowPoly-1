if (!variable_global_exists("bot_summary_active")) exit;
if (!global.bot_summary_active) exit;

// tunggu jeda sebelum klik diterima
if (current_time < global.bot_act_at) exit;

if (mouse_check_button_pressed(mb_left) || keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_enter)){
    scr_bot_summary_next();
}
