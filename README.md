Golfcremental (Godot 4.6)
Цикл: бьёшь мяч (тянуть назад + отпустить) -> гол -> открывается дерево прокачки ->
покупаешь узлы (ЛКМ) -> "НАЧАТЬ" -> расставляешь купленные объекты (ЛКМ поставить, ПКМ готово) -> новый раунд.
В дереве фон можно таскать мышкой, колесо - зум.

## Структура

* autoload/        events.gd (сигналы), game\_state.gd (очки, уровни, сейв)
* resources/       upgrade\_data.gd — узел дерева (Resource)
* data/upgrades/   \*.tres — узлы: parent\_id, tree\_pos, icon\_color, стоимость
* scenes/          main, ball, hole, level, objects, ui (upgrade\_tree, upgrade\_node, tree\_world, hud, balance\_pill)
* shaders/         bg\_squares (фон + ромбики), pixelate (пикселизация экрана), crt\_post (мягкий CRT), neon\_pulse (лёгкий пульс)
* scripts/util/    palette, ui\_style (тема), num\_fmt

