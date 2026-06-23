extends Node2D

@onready var title_screen_music: AudioStreamPlayer = $Music/TitleScreenMusic
@onready var gameplay_music: AudioStreamPlayer = $Music/GamePlayMusic
@onready var ending_music: AudioStreamPlayer = $Music/EndingMusic

@onready var attack_sound: AudioStreamPlayer = $SoundEffects/AttackSound
@onready var button_sound: AudioStreamPlayer = $SoundEffects/ButtonSound
@onready var dash_sound: AudioStreamPlayer = $SoundEffects/DashSound
@onready var death_sound: AudioStreamPlayer = $SoundEffects/DeathSound
@onready var jump_sound: AudioStreamPlayer = $SoundEffects/JumpSound
@onready var land_sound: AudioStreamPlayer = $SoundEffects/LandSound
@onready var level_complete_sound: AudioStreamPlayer = $SoundEffects/LevelCompleteSound
@onready var logo_sound: AudioStreamPlayer = $SoundEffects/LogoSound


func play_music(music: AudioStreamPlayer) -> void:
	stop_all_music()
	if music:
		music.play()

func stop_all_music() -> void:
	for music in $Music.get_children():
		if music is AudioStreamPlayer:
			music.stop()


func play_sfx(sfx: AudioStreamPlayer) -> void:
	if sfx:
		sfx.play()
