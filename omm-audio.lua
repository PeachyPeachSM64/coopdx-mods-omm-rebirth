-- Local variables for globally defined variables and functions --
------------------------------------------------------------------

function omm_sound_play(id, pos, volume)
    if id then audio_sample_play(id, pos, volume or 1) end
end

function omm_character_death_sound_play(type, m)
    if m.character.type == CT_LUIGI or m.character.type == CT_WALUIGI then
        if type == 0 then omm_sound_play(OMM_SOUND_EVENT_DEATH_LUIGI, m.pos, 0.9) end
        if type == 1 then omm_sound_play(OMM_SOUND_EVENT_DEATH_LUIGI_WATER, m.pos, 0.9) end
        if type == 2 then omm_sound_play(OMM_SOUND_EVENT_DEATH_LUIGI_FALL, m.pos, 0.9) end
    elseif m.character.type == CT_WARIO then
        if type == 0 then omm_sound_play(OMM_SOUND_EVENT_DEATH_WARIO, m.pos, 0.9) end
        if type == 1 then omm_sound_play(OMM_SOUND_EVENT_DEATH_WARIO_WATER, m.pos, 0.9) end
        if type == 2 then omm_sound_play(OMM_SOUND_EVENT_DEATH_WARIO_FALL, m.pos, 0.9) end
    else
        if type == 0 then omm_sound_play(OMM_SOUND_EVENT_DEATH_MARIO, m.pos, 0.9) end
        if type == 1 then omm_sound_play(OMM_SOUND_EVENT_DEATH_MARIO_WATER, m.pos, 0.9) end
        if type == 2 then omm_sound_play(OMM_SOUND_EVENT_DEATH_MARIO_FALL, m.pos, 0.9) end
    end
end
