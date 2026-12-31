event_inherited()
if (!wb_sola && instance_exists(obj_levelmanager) && obj_levelmanager.editor == 1)
{
    var _p = wb_pareja()
    if (_p != noone)
    {
        _p.wb_sola = true
        with (_p) instance_destroy()
    }
}
