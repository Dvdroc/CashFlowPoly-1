if(visible){
	if(global.uiblocking) exit;
	var mx = device_mouse_x_to_gui(0);
	var my = device_mouse_y_to_gui(0);

	if mouse_check_button_pressed(mb_left)
	{
	    // tombol +
	    if point_in_rectangle(mx,my,ui_x + 190, ui_y + 140, ui_x + 220, ui_y + 170)
	    {
	        quantity += 1;
	    }

	    // tombol -
	    if point_in_rectangle(mx,my,ui_x + 150, ui_y + 140, ui_x + 180, ui_y + 170)
	    {
	        if(quantity > 0) quantity -= 1;
	    }
		
		 if point_in_rectangle(mx,my,ui_x+190,ui_y+70,ui_x+220,ui_y+110)
	    {
	        if(global.harga_emas < max_harga)
	        global.harga_emas += 1;
	    }

	    // tombol -
	    if point_in_rectangle(mx,my,ui_x+150,ui_y+70,ui_x+190,ui_y+110)
	    {
	        if(global.harga_emas > min_harga)
	        global.harga_emas -= 1;
	    }

	    // BELI
	    if point_in_rectangle(mx,my,ui_x + 40, ui_y + 180, ui_x + 160, ui_y + 230)
	    {
	        if(global.Uang >= global.harga_emas * quantity)
	        {
	            scr_action_begin();
	            global.Uang -= (global.harga_emas * quantity);
	            global.inventory[? "Emas"] += quantity;
	            scr_action_end("beli_emas", {
	                harga: global.harga_emas,
	                jumlah: quantity
	            }, quantity > 0);
				scr_investasi_next();
				room_restart();
	        }
	    }

	    // JUAL
	    if point_in_rectangle(mx,my,ui_x + 200, ui_y + 180, ui_x + 320, ui_y + 230)
	    {
	        if(global.inventory[? "Emas"] >= quantity)
	        {
	            scr_action_begin();
	            global.inventory[? "Emas"] -= quantity;
	            global.Uang += (global.harga_emas * quantity);
	            scr_action_end("jual_emas", {
	                harga: global.harga_emas,
	                jumlah: quantity
	            }, quantity > 0);
				scr_investasi_next();
				room_restart();
	        }
	    }
	}
}