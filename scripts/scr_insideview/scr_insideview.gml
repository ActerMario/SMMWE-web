function scr_insideview() {
	if (mouse_y > vista_y() && mouse_y < ((vista_y() + vista_h()) - 1) && mouse_x > vista_x() && mouse_x < ((vista_x() + vista_w()) - 1))
	    return 1;
	else
	    return 0;



}
