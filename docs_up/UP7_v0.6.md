# УП 7 · v0.6 — ООП-классы, модульность и карта кода (MIAMI DRIVE 3D)

## 1. Иерархия классов и модульность
Проект строго разделён на независимые пространства имён (`MiamiDrive3D.*`), все идентификаторы классов и методов на английском языке, ресурсы GPU/аудио освобождаются через интерфейс `IDisposable`:
- **Графика и рендер (`MiamiDrive3D.Engine`)**:
  - `Gl` (`Engine/Gl.cs`) — низкоуровневый загрузчик OpenGL 3.3 Core через Win32 WGL (MSAA, VSync).
  - `ShaderProgram` / `Shaders` (`Engine/Shaders.cs`) — компиляция и линковка 6 GLSL-шейдеров (тени, PBR-мир, анимированный океан, скайбокс, ACES+Bloom, 2D HUD).
  - `GpuMesh`, `CarRenderModel`, `NpcVehicleModel`, `CityModelData` (все `IDisposable`), `GlbLoader` (`Engine/GlbLoader.cs`) — загрузка `.glb` с исправлением вывернутых зеркальных нормалей/дверей и разделением колёс.
  - `GameRenderer : IDisposable` (`Engine/GameRenderer.cs`) — конвейер рендера (Shadow FBO → MSAA/HDR FBO → Post-FX).
- **Физика и коллизии (`MiamiDrive3D.Physics`)**:
  - `VehiclePhysics` (`Physics/VehiclePhysics.cs`) — модель Бекмана/Пачейки с шагом `1/120 с`, 4-колёсной подвеской, АКПП/МКПП, ABS/TCS.
  - `SpatialCollider` (`Physics/SpatialCollider.cs`) — пространственный грид, расчёт сжатия 4 пружин/амортизаторов и стен.
  - `PlayerFootController` (`Physics/PlayerFootController.cs`) — контроллер ходьбы пешком с гравитацией и коллизиями.
- **Мир, звук, камеры и интерфейс**:
  - `TrafficLightSystem`, `NpcTrafficManager`, `MissionSystem`, `MiamiConfig` (`World/`).
  - `EngineAudio : ISampleProvider, IDisposable` (`Audio/EngineAudio.cs`) — 44.1 кГц стерео-микшер на NAudio.
  - `CameraRig` (`Cameras/CameraRig.cs`) — 5 режимов автокамеры, статичная камера меню, пешая камера, зум и «ширик» (FOV).
  - `HudRenderer : IDisposable` (`UI/HudRenderer.cs`) — рендер меню, гаража, тюнинга, настроек, карты и спидометра.
  - `GameForm : Form` (`Program.cs`) — WinForms-окно, игровой цикл `PeekMessage`, ввод и CLI-тесты.

## 2. Таблица «Где в моём коде»
| Что | Файл и метод |
|-----|--------------|
| Точка входа и CLI-проверки | `Program.cs` (`Main()`, `RunSelfTests()`, `RunSmokeGl()`) |
| Инициализация окна, OpenGL и загрузки | `Program.cs` (`GameForm.OnHandleCreated()`, `OnShown()`) |
| Статичное главное меню, гараж, тюнинг, настройки | `UI/HudRenderer.cs` (`DrawLeftMainMenu()`, `DrawGaragePanel()`, `DrawTuningPanel()`, `DrawSettingsPanel()`) |
| Физика авто и 4-колёсная подвеска | `Physics/VehiclePhysics.cs` (`Update()`, `Step()`) + `Physics/SpatialCollider.cs` (`ResolveVehicle()`) |
| Выход/вход из машины (`F`) и респавн (`R`) | `Program.cs` (`ToggleExitEnterCar()`, `RespawnPlayerToNearestRoad()`) |
| Трафик NPC и светофоры | `World/NpcTrafficManager.cs` (`Update()`) + `World/TrafficLightSystem.cs` (`GetAspect()`) |
| Заработок `$` (парковка, радары, спринт, дрифт) | `World/MissionSystem.cs` (`Update()`) + `Config/SaveManager.cs` (`AddMoney()`) |
| Камеры, зум дистанции и «ширик» (FOV) | `Cameras/CameraRig.cs` (`UpdateDriving()`, `AdjustDistanceZoom()`, `CycleWidePreset()`) |
| Звук двигателей, турбины и эффектов | `Audio/EngineAudio.cs` (`Read()`, `SynthesizeContinuousEngine()`, `UpdateTelemetry()`) |
| Хранение прогресса, покупок и настроек | `Config/SaveManager.cs` (`Load()`, `Save()`, `BuyOrSelectCar()`, `ApplyCheatCode()`) |

## 3. Чек-лист готовности архитектуры
- [x] Нативная сборка `.exe` без браузера и Unity (`dotnet build -c Release`, 0 ошибок).
- [x] Короткая и чистая декомпозиция по 7 папкам (`Config`, `Engine`, `Physics`, `Audio`, `World`, `Cameras`, `UI`).
- [x] Корректная очистка неуправляемых ресурсов (`IDisposable` для OpenGL буферов, текстур, шейдеров, GDI+ и `WaveOutEvent`).
- [x] Проверка всех 8 3D-моделей авто, 23 NPC, аудио и OpenGL 3.3 Core автоматизирована (`--self-test` 11/11, `--smoke-gl` `Gl.GetError()=0`).
- [x] Сохранение/загрузка состояния и валидация покупок/читов изолированы в `SaveManager`.

## 4. Сдача через GitHub (v0.6)
```bash
git add .
git commit -m "v0.6: модульная ООП-архитектура C#/.NET 8, OpenGL 3.3 и 4-колёсная подвеска"
git tag v0.6
git push
git push origin v0.6
```
