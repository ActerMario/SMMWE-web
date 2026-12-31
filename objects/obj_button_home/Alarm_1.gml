switch (bh_cual())
{
    case 0:
        room_goto(rm_editor)
        break
    case 1:
        room_goto(rm_course_world)   // Desafío de Mario Sin Fin
        break
    case 2:
    case 4:
    case 5:
        room_goto(rm_course_world)
        break
    case 3:
        room_goto(rm_guardabot)
        break
}


