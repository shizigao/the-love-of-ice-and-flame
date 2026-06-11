extends Node

## 全局事件：障碍物击中玩家，携带伤害值
signal obstacle_hit_player(damage: float, source_node: Node2D, target_node: AbstractCharacter)
## 玩家死亡
signal character_died(character: AbstractCharacter)
## 角色捡得生命值恢复道具
signal get_health_potion(health_value: float, source_node: Node2D, target_node: AbstractCharacter)
## 角色捡得火焰瓶,value表示增加使用技能2的次数
signal get_fireball_in_bottle(value: int, source_node: Node2D, target_node: AbstractCharacter)
## 角色捡得火焰核心
signal get_firecore(value: int, source_node: Node2D, target_node: AbstractCharacter)
## 角色捡得现石
signal get_reality_stone(source_node: Node2D, target_node: AbstractCharacter)
## 角色捡得冰锥瓶
signal get_ice_pick_in_bottle(value: int, source_node: Node2D, target_node: AbstractCharacter)
## 角色捡得寒冰核心
signal get_icecore(value: int, source_node: Node2D, target_node: AbstractCharacter)
## 角色捡得心火
signal get_heartfire(source_node: Node2D, target_node: AbstractCharacter)
## 玩家改变速度
signal character_speed_change(rate: float, time: float, source_node: Node2D, target_node: AbstractCharacter)
## 关卡进度改变
signal level_progress_changed()
## 场景速度改变
signal scene_move_speed_changed()
## 显示notice图标（index为对应图标的编号，0-2，time为显示的秒数）
signal show_notice(player_role : int, index: int, time: float)
## 生成三堵冰墙
signal generate_ice_wall()
## 焦虑型释放技能1
signal anxious_character_use_ability_1()
## 焦虑型释放技能3（由object_controller负责清屏）
signal anxious_character_use_ability_3()
## 回避型释放技能1
signal avoidant_character_use_ability_1()
## 回避型释放技能3
signal avoidant_character_use_ability_3()
## 模拟焦虑型释放技能
signal anxious_character_simulator_use_ability_1()
## 模拟回避型释放技能
signal avoidant_character_simulator_use_ability_1()
## 切换场景的信号（1）
signal change_scene()
## 切换场景的信号（2）
signal change_scene_2()
## 切换场景的信号（3）
signal change_scene_3()
## 切换到结局1
signal change_to_ending_1()
## 切换到结局2
signal change_to_ending_2()
## 切换到结局3
signal change_to_ending_3()
## 切换到结局4
signal change_to_ending_4()
## 游戏暂停
signal game_paused()
## 游戏继续
signal game_continue()

## 玩家1或2改变当前所处的道路
signal player_change_line(player_role : int, current_line_index : int)
## 分数改变
signal score_changed()


# 全局参数，用于在场景间共享或传递
## 过场文字
var transition_dialogue_text: Array[Dialog] 
## 下一个场景的名字，用于切换下一个场景
var next_scene: String

## 关卡进度（已实现改变时自动发出信号level_progress_changed）
var level_progress: float = 0:
	set(value):
		level_progress = value
		# 发送关卡进度改变信号
		level_progress_changed.emit()
		
## 关卡进度的最大值（源）
var level_progress_max: float = 100

# 三条道路对应的y轴坐标
var line1_y_position = 600
var line2_y_position = 1000
var line3_y_position = 1400
var line_y_position = [line1_y_position, line2_y_position, line3_y_position]
## 生成物生成的x坐标
var generator_x = 2800
## 地面和天空的y坐标偏移量
var ground_offset_y = 50
var sky_offset_y = 260
## 玩家目前所在的道路
var player_current_line : Array[int] = [0, 0]

## 三条道路的生成物占用情况。若被占用，则不能生成在该位置
var line_ground_occupied: Array[bool] = [false, false, false]
var line_sky_occupied: Array[bool] = [false, false, false]

## 场景向左移动的速度（已实现改变时自动发出信号scene_move_speed_changed）
var scene_move_speed : float = -800:
	set(value):
		scene_move_speed = value
		scene_move_speed_changed.emit()
## 场景最初的移速
var scene_origin_move_speed : float = -800
		
## 各种物体的生成间隔（参考）
var ice_generate_interval: float = 1.0
var ice_pick_generate_interval: float = 1.0
var health_potion_generate_interval: float = 5.0
var fireball_in_bottle_generate_interval: float = 6.0
var reality_stone_generate_interval: float = 12.0
var snowstorm_generate_interval: float = 5.0

## 窗口大小
var screen_width: int = 2560
var screen_height: int = 1600
## 场景3中用于记录焦虑型使用“热情”技能的时间戳，将在场景4中对应时刻释放
var ability_1_timestamps : Array[float] = []
## 焦虑型拾取了多少现石
var reality_stone_got : int = 0
## 回避型的冰封值
var frozen_degree : float = 0
## 双人模式中的游戏分数
var score_2p : int = 0:
	set(value):
		score_2p = value
		score_changed.emit()
