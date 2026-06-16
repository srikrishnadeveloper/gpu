# DirectX, Vulkan & OpenGL Runtimes — Complete Fix Guide

## 1. DirectX Runtime Location
- `C:\Windows\System32\d3d*.dll` — DirectX core DLLs
- `C:\Windows\System32\dxgi.dll` — DXGI (DirectX Graphics Infrastructure)
- `C:\Windows\System32\d3dcompiler_*.dll` — HLSL shader compilers
- `C:\Windows\System32\D3DSCache\` — Shader cache

## 2. Completely Reinstall DirectX
Method 1: **DirectX End-User Runtime Web Installer** (Microsoft)
- dxwebsetup.exe — installs missing DX9-11 components
- Does NOT overwrite newer files

Method 2: **DirectX SDK** (June 2010)
- Full SDK install
- Includes debug layers, tools

Method 3: **DISM repair**
```
DISM /Online /Cleanup-Image /RestoreHealth
sfc /scannow
```

## 3. DirectX Feature Levels
- RTX 4050: Feature Level 12_2 (D3D12 Ultimate)
- Features: DirectX Raytracing 1.1, Mesh Shaders, Sampler Feedback, Variable Rate Shading
- Check: `dxdiag` → Display → DDI Version: 12 (FL 12_2)

## 4. DirectX 12 Ultimate Features
- Hardware support required + proper driver + WDDM 3.0+
- Disable via: Not possible (hardware capability)
- Workaround: Force D3D12 on feature level 11_0 via registry

## 5. Vulkan Runtime
- Installed with NVIDIA driver: `C:\Windows\System32\vulkan-1.dll`
- Installer: `VulkanRT-installer.exe` from LunarG
- Check: `vulkaninfo` (comes with Vulkan SDK)
- Version currently: 1.3.xxx (depends on driver)

## 6. OpenGL ICD
- NVIDIA OpenGL driver: `nvoglv64.dll` in System32
- Registry: `HKLM\SOFTWARE\Khronos\OpenGL\Drivers`
- `MESA` library: 3rd party alternative (not recommended)

## 7. CUDA Runtime
- NVIDIA CUDA driver: `nvcuda.dll` in System32
- Standalone CUDA Toolkit: includes `nvcc`, `cudart.dll`
- Check version: `nvidia-smi` shows CUDA version
- Code 43 can occur if CUDA driver fails to initialize

## 8. DXDiag Complete Analysis
```
dxdiag /x output.xml
```
Check for:
- DirectX Version: 12
- DDI Version: 12
- Feature Levels
- Driver Model: WDDM 3.x
- Driver Date/Version match NVIDIA.com

## 9. DirectX Debug Layer
Enable via: Windows Features → Graphics Tools
Logs D3D12/DXGI errors to debug output
Use: `D3D12GetDebugInterface()`

## 10. DXVK (DirectX to Vulkan Translation)
- Translates D3D9/10/11 to Vulkan
- **Diagnostic use:** If GPU works with DXVK but fails with native D3D → driver bug in native D3D path
- Place `dxgi.dll` + `d3d11.dll` in game folder
- Not for permanent use (performance varies)

## 11. VKD3D / Proton
- Translates D3D12 to Vulkan (for Linux/Wine)
- Windows usage limited to testing

## 12. DirectX Error Codes
| Error | Meaning |
|-------|---------|
| DXGI_ERROR_DEVICE_HUNG (0x887A0006) | GPU TDR occurred |
| DXGI_ERROR_DEVICE_REMOVED (0x887A0005) | GPU driver reset |
| DXGI_ERROR_DEVICE_RESET (0x887A0007) | GPU crashed and reset |
| D3DERR_INVALIDCALL | Wrong API usage |

## 13. GPU Cache Clearing
```
# All GPU caches
del /s /q %ProgramData%\NVIDIA Corporation\NV_Cache\*.*
del /s /q %LOCALAPPDATA%\NVIDIA\DXCache\*.*
del /s /q %LOCALAPPDATA%\NVIDIA\GLCache\*.*
del /s /q %LOCALAPPDATA%\D3DSCache\*.*
```
Then reboot.

## 14. Graphics Tools Feature
Turn Windows features on or off → `Graphics Tools`
Enables:
- D3D Debug Layer
- GPU Performance Counters
- GPU Validation Layer
- D3D12 GPU Upload Heap Support

## 15. Windows Advanced Graphics Options
Settings → System → Display → Graphics → Default graphics settings
- Hardware-accelerated GPU scheduling
- Variable refresh rate
- Optimizations for windowed games

## 16. DirectX 9 Legacy Components
Windows 11 ships D3D9 as part of OS
Legacy DirectX features (DX9 below):
- Windows Features → Legacy Components → DirectPlay
- Some older games need this

## 17. Agility SDK
Allows games to use newer D3D12 features on older Windows versions
Runtime: `d3d12core.dll` in app folder
Check: Game uses `D3D12SDKVersion` in EXE
