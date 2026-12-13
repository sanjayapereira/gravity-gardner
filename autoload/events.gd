extends Node

signal money_changed(amount: float)
signal show_message(text: String)    # short on-screen notice (errors, tips)
signal upgrade_bought(id: String)
signal plant_harvested(crop_id: String)
signal storm_started
signal storm_ended
signal game_won
signal game_lost
signal diamond_gained          # +0.1 diamond (5 good pumpkins sold)
signal reward_unlocked(title: String, text: String)
signal crops_died             # plants died without water: play the crops_died notice
