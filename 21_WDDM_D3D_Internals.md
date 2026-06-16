# WDDM & DirectX Internals — Complete Software Fix Guide

## 1. WDDM Versions
- WDDM 3.0 — Windows 11 21H2
- WDDM 3.1 — Windows 11 22H2/23H2
- WDDM 3.2 — Windows 11 24H2+
- Check with: `dxdiag` → Display tab → Driver Model

## 2. HAGS — Hardware Accelerated GPU Scheduling
- Registry: `HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\HwSchMode`
- 0 = Off, 1 = On, 2 = Auto
- Toggle to test if GPU init improves

## 3. DirectX Repair Methods
- **dxdiag** — check for problems
- **DirectX End-User Runtime Web Installer** — Microsoft official
- **DISM /Online /Cleanup-Image /RestoreHealth** — repair system files
- **sfc /scannow** — check system file integrity

## 4. DirectX Debug Layer
Enable Graphics Tools: `Turn Windows features on or off` → `Graphics Tools`
Enables:
- Direct3D Debug Layer (D3D11/D3D12)
- GPU Validation Layer
- DXGI Debug Layer

## 5. Shader Cache Clear
Delete folders:
- `%ProgramData%\NVIDIA Corporation\NV_Cache\*`
- `%LOCALAPPDATA%\NVIDIA\DXCache\*`
- `%LOCALAPPDATA%\NVIDIA\GLCache\*`
- `%LOCALAPPDATA%\D3DSCache\*`

## 6. DirectX Feature Level
- RTX 4050 supports D3D12 Ultimate (Feature Level 12_2)
- Force through registry: `HKLM\SOFTWARE\Microsoft\Direct3D\Drivers`
- Check with: `dxdiag` or `D3D12 GPU Query`

## 7. Vulkan Runtime
- Installed with NVIDIA driver
- Independent installer available from LunarG
- Check version: `vulkaninfo`

## 8. OpenGL ICD
- NVIDIA OpenGL driver: `opengl32.dll` in System32 (redirect to nvoglv64.dll)
- Registry: `HKLM\SOFTWARE\Khronos\OpenGL\Drivers`

## 9. CUDA Runtime
- Installed with NVIDIA driver or standalone
- Check: `nvidia-smi` shows CUDA version

## 10. NVAPI (NVIDIA API)
- `nvapi64.dll` in System32
- Used by monitoring tools, games, and apps
- Can be corrupted by partial driver installs

## 11. GPU Performance Counters
- Enable via: `lodctr /E:GPU`
- Monitor with: `perfmon` or `typeperf "\GPU Adapter Memory\Dedicated Usage"`

## 12. ETW GPU Tracing
- Provider GUID: `{B7E54B5D-0D8A-4C8E-B4B7-5927C6EAD0E5}` (GPU Tracing)
- Capture: `wpr -start GPU -start GPUActivity -start Microsoft.Windows.Kernel.Graphics` then `wpr -stop capture.etl`
- Analyze: `gpuview` or `wpa`

## 13. WDDM Adapter Enumeration
- Windows enumerates GPU adapters during boot
- Multiple adapters (Intel + NVIDIA) use Optimus/PRIME
- Changing adapter order: Not directly supported, but can disable iGPU to force dGPU
