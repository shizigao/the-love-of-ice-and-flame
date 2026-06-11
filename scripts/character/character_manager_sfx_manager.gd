extends Node
class_name CharacterManagerSFXManager
var tmp_index : int = 0
## 子类可重写音效播放函数
func play_sfx_character_get_hurt():
	AudioManager.play_SFX(AudioManager.sfx_hurt)
	
func play_sfx_get_health_potion():
	AudioManager.play_SFX(AudioManager.sfx_bottle)

func play_sfx_character_speed_down():
	AudioManager.play_SFX(AudioManager.sfx_bottle)

func play_sfx_change_line():
	AudioManager.play_SFX(AudioManager.sfx_swift)

func play_sfx_anxious_ability_1():
	AudioManager.play_SFX(AudioManager.sfx_dash)
func play_sfx_avoidant_ability_1():
	AudioManager.play_SFX(AudioManager.sfx_ice_freezing, 10)
func play_sfx_anxious_ability_2():
	AudioManager.play_SFX(AudioManager.sfx_fireball)
func play_sfx_avoidant_ability_2():
	AudioManager.play_SFX(AudioManager.sfx_ice_magic)
func play_sfx_anxious_ability_3():
	AudioManager.play_SFX(AudioManager.sfx_fireball)
func play_sfx_avoidant_ability_3():
	tmp_index = AudioManager.play_SFX(AudioManager.sfx_clock_ticking)
func stop_sfx_avoidant_ability_3():
	AudioManager.stop_play_SFX(tmp_index)
func play_sfx_anxious_get_hurt():
	AudioManager.play_SFX(AudioManager.sfx_femal_get_hurt)
func play_sfx_avoidant_get_hurt():
	AudioManager.play_SFX(AudioManager.sfx_male_get_hurt)

func play_sfx_get_fireball_in_bottle():
	AudioManager.play_SFX(AudioManager.sfx_bottle)
func play_sfx_get_reality_stone():
	AudioManager.play_SFX(AudioManager.sfx_stone_dropping)
func play_sfx_get_firecore():
	AudioManager.play_SFX(AudioManager.sfx_bottle)
func play_sfx_get_ice_pick_in_bottle():
	AudioManager.play_SFX(AudioManager.sfx_bottle)
func play_sfx_get_icecore():
	AudioManager.play_SFX(AudioManager.sfx_bottle)
func play_sfx_get_heartfire():
	AudioManager.play_SFX(AudioManager.sfx_ice_cracking)
func play_sfx_can_not_use_ability():
	AudioManager.play_SFX(AudioManager.sfx_wrong , -10)
