function outside_view() //gml_Script_outside_view
{
    if (x < vista_x() - 32 || x > vista_x() + vista_w() + 32 || y < vista_y() - 32 || y > vista_y() + vista_h() + 32)
        return 1;
    else
        return 0;
}
