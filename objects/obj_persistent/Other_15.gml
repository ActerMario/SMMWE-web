/*
with obj_sm4j_jump
	instance_destroy()
/**/
if (vk_saltos == 0)
    exit
virtual_key_delete(mobile_keys[4])
virtual_key_delete(mobile_keys[5])
virtual_key_delete(mobile_keys[6])
if (vk_pausa == 1)
    virtual_key_delete(mobile_keys[7])
vk_pausa = 0
virtual_key_delete(mobile_keys[8])
vk_saltos = 0

