## 全局音效管理器
extends Node

## 枚举
enum Bus{
	MASTER,
	MUSIC,
	SFX
}
const MUSIC_BUS = "Music"
const SFX_BUS = "SFX"
## 音乐播放器配置
## 音乐播放器个数
var music_audio_player_count : int = 2
var SFX_audio_player_count : int = 6
## 当前正在播放的音乐播放器序号
var current_music_audio_index : int = 0
## 音乐播放器存放的数组
var music_players : Array[AudioStreamPlayer]
## 音效播放器存放的数组
var SFX_players : Array[AudioStreamPlayer]
## 音乐渐入渐出持续时间
var music_fade_duration: float = 0.2

## 音乐资源（可直接在外部调用并传入play_music方法）
## 音乐来源标注在后面
var music_cute_jump: AudioStream # 乌鸦Producer
var music_lantern: AudioStream # 乌鸦Producer
var music_rest_time: AudioStream # 乌鸦Producer
var music_pink_blood: AudioStream # 乌鸦Producer
var music_mother_goose: AudioStream # 乌鸦Producer
var music_anxious_heart_in_slow_motion: AudioStream # sunov4.5-all
var music_golden_rate : AudioStream # 乌鸦Producer
var music_dragon_flame : AudioStream # Kirara Magic
var music_check_mate : AudioStream # Kirara Magic
var music_unicorn : AudioStream # UnicornPhantom

## 音效资源（可直接在外部调用并传入play_SFX方法）
## 音效来源标注在后面
var sfx_bottle : AudioStream # Pixabay
var sfx_button_click  : AudioStream # Pixabay
var sfx_clock_ticking  : AudioStream # Pixabay
var sfx_cinematic_sound  : AudioStream # Pixabay
var sfx_femal_get_hurt  : AudioStream # Pixabay
var sfx_fireball  : AudioStream
var sfx_hurt  : AudioStream # Pixabay
var sfx_ice_freezing : AudioStream # Pixabay
var sfx_ice_cracking : AudioStream # Pixabay
var sfx_ice_magic : AudioStream # Pixabay
var sfx_land : AudioStream # Pixabay
var sfx_lava_loop : AudioStream # Pixabay
var sfx_male_get_hurt : AudioStream # Pixabay
var sfx_putting_ice_cubes_in_a_bottle : AudioStream # Pixabay
var sfx_running : AudioStream # Pixabay
var sfx_running_loop : AudioStream # Pixabay
var sfx_shield_guard : AudioStream # Pixabay
var sfx_stone_dropping : AudioStream # Pixabay
var sfx_water_pouring : AudioStream # Pixabay
var sfx_dash : AudioStream # Pixabay
var sfx_swift : AudioStream # Pixabay
var sfx_lose_game : AudioStream # Pixabay
var sfx_wrong : AudioStream # Pixabay
func _ready() -> void:
	_init_music_manager()
	_init_SFX_manager()
	_init_music_resources()
	_init_SFX_resources()
	
## 初始化音乐播放器
func _init_music_manager():
	for i in music_audio_player_count:
		var music_player = AudioStreamPlayer.new()
		music_player.bus = MUSIC_BUS
		# 游戏暂停时音乐依然继续播放
		#music_player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(music_player)
		music_players.append(music_player)

## 初始化音效播放器	
func _init_SFX_manager():
	for i in SFX_audio_player_count:
		var SFX_player = AudioStreamPlayer.new()
		SFX_player.bus = SFX_BUS
		add_child(SFX_player)
		SFX_players.append(SFX_player)
		# 给最后一个播放器设置可在暂停时播放，用于播放死亡音效
		if i == SFX_audio_player_count - 1:
			SFX_players[i].process_mode = Node.PROCESS_MODE_ALWAYS
		
## 加载音乐资源
func _init_music_resources():
	music_cute_jump = preload("res://assets/musics/Cute Jump.mp3")
	music_cute_jump.loop = true
	music_lantern = preload("res://assets/musics/Lantern.mp3")
	music_lantern.loop = true
	music_rest_time = preload("res://assets/musics/Rest time.mp3")
	music_rest_time.loop = true
	music_pink_blood = preload("res://assets/musics/粉色血液.mp3")
	music_pink_blood.loop = true
	music_mother_goose = preload("res://assets/musics/おやすみ,Mother Goose.mp3")
	music_mother_goose.loop = true
	music_anxious_heart_in_slow_motion = preload("res://assets/musics/Anxious Hearts in Slow Motion.mp3")
	music_anxious_heart_in_slow_motion.loop = true
	music_golden_rate = preload("res://assets/musics/1：0.618(loop).mp3")
	music_golden_rate.loop = true
	music_dragon_flame = preload("res://assets/musics/Dragonflame.mp3")
	music_dragon_flame.loop = true
	music_check_mate = preload("res://assets/musics/Checkmate.mp3")
	music_check_mate.loop = true
	music_unicorn = preload("res://assets/musics/独角.mp3")
	music_unicorn.loop = true
	
## 初始化音效资源
func _init_SFX_resources():
	sfx_bottle = preload("res://assets/sound_effects/bottle.mp3")
	sfx_button_click = preload("res://assets/sound_effects/button-click.mp3")
	sfx_clock_ticking = preload("res://assets/sound_effects/clock_ticking.mp3")
	sfx_cinematic_sound = preload("res://assets/sound_effects/dragon-studio-whoosh-cinematic-sound-effect-376889.mp3")
	sfx_femal_get_hurt = preload("res://assets/sound_effects/female_get_hurt.mp3")
	sfx_fireball = preload("res://assets/sound_effects/fireball.mp3")
	sfx_hurt = preload("res://assets/sound_effects/hurt.mp3")
	sfx_ice_freezing = preload("res://assets/sound_effects/ice-freezing.mp3")
	sfx_ice_cracking = preload("res://assets/sound_effects/ice_cracking.mp3")
	sfx_ice_magic = preload("res://assets/sound_effects/ice_magic.mp3")
	sfx_land = preload("res://assets/sound_effects/land.mp3")
	sfx_lava_loop = preload("res://assets/sound_effects/lava_loop.mp3")
	sfx_male_get_hurt = preload("res://assets/sound_effects/male_get_hurt.mp3")
	sfx_putting_ice_cubes_in_a_bottle = preload("res://assets/sound_effects/putting-ice-cubes-in-a-glass.mp3")
	sfx_running = preload("res://assets/sound_effects/running.mp3")
	sfx_running.loop = true
	sfx_running_loop = preload("res://assets/sound_effects/running_loop.mp3")
	sfx_shield_guard = preload("res://assets/sound_effects/shield_guard.mp3")
	sfx_stone_dropping = preload("res://assets/sound_effects/stone_dropping.mp3")
	sfx_water_pouring = preload("res://assets/sound_effects/water_pouring.mp3")
	sfx_dash = preload("res://assets/sound_effects/dash.mp3")
	sfx_swift = preload("res://assets/sound_effects/swift.mp3")
	sfx_lose_game = preload("res://assets/sound_effects/lose_game.mp3")
	sfx_wrong = preload("res://assets/sound_effects/wrong.mp3")
	
## 播放指定音乐（由AudioManager播放）
func play_music(audio : AudioStream, volume_db : int = 0) -> void:
	# 获取当前音乐播放器
	var current_audio_player := music_players[current_music_audio_index]
	## 如果传入的音乐和当前播放的音乐是同一个，则直接返回
	#if current_audio_player.stream == audio:
		#return
	# 获取空的音乐播放器
	var empty_audio_player_index = 0 if current_music_audio_index == 1 else 1
	var empty_audio_player := music_players[empty_audio_player_index]
	# 进行音乐切换
	play_and_fade_in(empty_audio_player, audio)
	fade_out_and_stop(current_audio_player)
	# 改变分贝
	empty_audio_player.volume_db = volume_db
	# 改变当前正在播放的音乐器序号
	current_music_audio_index = empty_audio_player_index
	
## 停止播放当前音乐
func stop_play_current_music():
	# 获取当前音乐播放器
	var current_audio_player := music_players[current_music_audio_index]
	current_audio_player.stop()
## 暂停播放当前音乐
func pause_play_current_music():
	# 获取当前音乐播放器
	var current_audio_player := music_players[current_music_audio_index]
	current_audio_player.stream_paused = true
## 继续播放当前音乐
func continue_play_current_music():
	# 获取当前音乐播放器
	var current_audio_player := music_players[current_music_audio_index]
	current_audio_player.stream_paused = false
	
## 播放指定音效（由AudioManager播放，返回用于播放的音效播放器的序号）
func play_SFX(audio : AudioStream, volume_db : int = 0) -> int:
	for i in SFX_audio_player_count:
		var sfx_audio_player = SFX_players[i]
		if not sfx_audio_player.playing:
			sfx_audio_player.stream = audio
			sfx_audio_player.volume_db = volume_db
			sfx_audio_player.play()
			return i
	return -1 # 返回-1，表示没有空闲音效播放器
	
## 播放指定音效（游戏暂停时也可播放）
func play_SFX_always(audio : AudioStream, volume_db : int = 0) -> int:
	var sfx_audio_player = SFX_players[SFX_audio_player_count - 1]
	if not sfx_audio_player.playing:
		sfx_audio_player.stream = audio
		sfx_audio_player.volume_db = volume_db
		sfx_audio_player.play()
	return SFX_audio_player_count - 1
	
## 停止指定音效播放器（index为传入的播放器序号）
func stop_play_SFX(index : int) -> void:
	if (index < 0 || index >= SFX_players.size()):
		printerr("非法播放器序号")
		return
	else:
		SFX_players[index].stop()
		
## 音乐渐入
func play_and_fade_in(audio_player: AudioStreamPlayer, audio: AudioStream):
	audio_player.stream = audio
	audio_player.play()
	var tween: Tween = create_tween()
	tween.tween_property(audio_player, "volume_db", 0, music_fade_duration)
## 音乐渐出
func fade_out_and_stop(audio_player: AudioStreamPlayer):
	var tween : Tween = create_tween()
	tween.tween_property(audio_player, "volume_db", -40, music_fade_duration)
	await tween.finished
	audio_player.stop()
	audio_player.stream = null

## 播放指定音效（由节点自己传入AudioStreamPlayer播放）
func play_SFX_by_self(audio: AudioStream, player: AudioStreamPlayer, volume_db : int = 0):
	# 先停止播放
	player.stop()
	player.stream = audio
	player.volume_db = volume_db
	player.play()
