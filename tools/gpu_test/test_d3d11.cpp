#include <windows.h>
#include <d3d11.h>
#include <d3d12.h>
#include <dxgi.h>
#include <dxgi1_2.h>
#include <dxgi1_3.h>
#include <stdio.h>
#include <stdarg.h>

#pragma comment(lib, "d3d11.lib")
#pragma comment(lib, "d3d12.lib")
#pragma comment(lib, "dxgi.lib")
#pragma comment(lib, "user32.lib")

static FILE* g_log = NULL;

static void log_print(const char* fmt, ...) {
    va_list args;
    va_start(args, fmt);
    vprintf(fmt, args);
    va_end(args);
    if (g_log) {
        va_start(args, fmt);
        vfprintf(g_log, fmt, args);
        va_end(args);
        fflush(g_log);
    }
    fflush(stdout);
}

static const char* fl_str(D3D_FEATURE_LEVEL fl) {
    switch (fl) {
        case D3D_FEATURE_LEVEL_9_1: return "9.1";
        case D3D_FEATURE_LEVEL_9_2: return "9.2";
        case D3D_FEATURE_LEVEL_9_3: return "9.3";
        case D3D_FEATURE_LEVEL_10_0: return "10.0";
        case D3D_FEATURE_LEVEL_10_1: return "10.1";
        case D3D_FEATURE_LEVEL_11_0: return "11.0";
        case D3D_FEATURE_LEVEL_11_1: return "11.1";
        case D3D_FEATURE_LEVEL_12_0: return "12.0";
        case D3D_FEATURE_LEVEL_12_1: return "12.1";
        default: return "?";
    }
}

LRESULT CALLBACK WndProc(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) {
    return DefWindowProc(hwnd, msg, wp, lp);
}

int main() {
    HRESULT hr;
    int phase = 0;

    SetThreadDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
    g_log = fopen("test_d3d11_log.txt", "w");

    log_print("=== GPU Fault Boundary Test v3 (Full Stress) ===\n\n");

    // Phase 1: Find NVIDIA adapter
    IDXGIAdapter1* nvidiaAdapter = NULL;
    IDXGIFactory2* factory = NULL;
    {
        log_print("Phase 1: Enumerate adapters...\n");
        IDXGIFactory1* f1 = NULL;
        hr = CreateDXGIFactory1(__uuidof(IDXGIFactory1), (void**)&f1);
        if (FAILED(hr)) { log_print("FAILED factory hr=0x%08X\n", hr); goto cleanup; }
        hr = f1->QueryInterface(__uuidof(IDXGIFactory2), (void**)&factory);
        if (FAILED(hr)) { log_print("FAILED factory2 hr=0x%08X\n", hr); f1->Release(); goto cleanup; }
        f1->Release();
        for (UINT i = 0; ; i++) {
            IDXGIAdapter1* a = NULL;
            hr = factory->EnumAdapters1(i, &a);
            if (hr == DXGI_ERROR_NOT_FOUND) break;
            DXGI_ADAPTER_DESC1 d; a->GetDesc1(&d);
            log_print("  [%d] %04X/%04X '%ls' VRAM=%llu MB\n",
                i, d.VendorId, d.DeviceId, d.Description, d.DedicatedVideoMemory/(1024*1024));
            if (d.VendorId == 0x10DE) { nvidiaAdapter = a; }
            else { a->Release(); }
        }
    }
    if (!nvidiaAdapter) { log_print("FATAL: No NVIDIA\n"); goto cleanup; }

    // Phase 2: Create hidden window
    HWND hwnd = NULL;
    {
        WNDCLASS wc = {}; wc.lpfnWndProc = WndProc;
        wc.hInstance = GetModuleHandle(NULL);
        wc.lpszClassName = "GPUTestWnd";
        RegisterClass(&wc);
        hwnd = CreateWindow("GPUTestWnd","GPUTest",WS_POPUP,0,0,640,480,NULL,NULL,wc.hInstance,NULL);
        if (!hwnd) { log_print("FAILED CreateWindow\n"); goto cleanup; }
    }
    log_print("Window created\n");

    // ============ TEST A: D3D11 AT 1920x1080 ============
    log_print("\n========== TEST A: D3D11 1920x1080 ==========\n");
    ID3D11Device* d11dev = NULL;
    ID3D11DeviceContext* d11ctx = NULL;
    IDXGISwapChain1* sc = NULL;
    ID3D11RenderTargetView* rtv = NULL;

    phase = 2;
    log_print("Phase 2: D3D11CreateDevice on NVIDIA...\n");
    D3D_FEATURE_LEVEL fl;
    hr = D3D11CreateDevice(nvidiaAdapter, D3D_DRIVER_TYPE_UNKNOWN, NULL, 0, NULL, 0,
        D3D11_SDK_VERSION, &d11dev, &fl, &d11ctx);
    if (FAILED(hr)) { log_print("FAILED hr=0x%08X\n", hr); goto testb; }
    log_print("OK FL=%s\n", fl_str(fl));

    log_print("Create swap chain 1920x1080...\n");
    {
        DXGI_SWAP_CHAIN_DESC1 scd = {};
        scd.Width = 1920; scd.Height = 1080;
        scd.Format = DXGI_FORMAT_R8G8B8A8_UNORM;
        scd.SampleDesc.Count = 1;
        scd.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT;
        scd.BufferCount = 2;
        scd.SwapEffect = DXGI_SWAP_EFFECT_FLIP_DISCARD;
        scd.Scaling = DXGI_SCALING_NONE;
        hr = factory->CreateSwapChainForHwnd(d11dev, hwnd, &scd, NULL, NULL, &sc);
        if (FAILED(hr)) {
            log_print("  1920x1080 failed hr=0x%08X, try 640x480...\n", hr);
            scd.Width = 640; scd.Height = 480;
            hr = factory->CreateSwapChainForHwnd(d11dev, hwnd, &scd, NULL, NULL, &sc);
        }
        if (FAILED(hr)) log_print("  Swap chain failed hr=0x%08X\n", hr);
        else log_print("  OK\n");
    }

    if (sc) {
        ID3D11Texture2D* bb = NULL;
        hr = sc->GetBuffer(0, __uuidof(ID3D11Texture2D), (void**)&bb);
        if (SUCCEEDED(hr)) {
            hr = d11dev->CreateRenderTargetView(bb, NULL, &rtv);
            bb->Release();
        }
        if (rtv) log_print("RTV OK\n");

        // Phase 3: Sustained Clear+Present (200 frames)
        phase = 3;
        log_print("Phase 3: 200 Present frames...\n");
        for (int i = 0; i < 200; i++) {
            float c[4] = { 0.1f, 0.2f * (i%3)/2.0f, 0.3f, 1.0f };
            d11ctx->ClearRenderTargetView(rtv, c);
            hr = sc->Present(1, 0);
            if (FAILED(hr)) { log_print("FAILED at frame %d hr=0x%08X\n", i, hr); break; }
            if (i % 50 == 0) log_print("  Frame %d\n", i);
        }
        log_print("OK\n");
    }

    // Phase 4: Staging buffer CPU write (16 MB)
    phase = 4;
    log_print("Phase 4: 16 MB staging write+read...\n");
    {
        ID3D11Buffer* sb = NULL;
        D3D11_BUFFER_DESC bd = {};
        bd.ByteWidth = 16 * 1024 * 1024;
        bd.Usage = D3D11_USAGE_STAGING;
        bd.CPUAccessFlags = D3D11_CPU_ACCESS_WRITE | D3D11_CPU_ACCESS_READ;
        hr = d11dev->CreateBuffer(&bd, NULL, &sb);
        if (FAILED(hr)) { log_print("  Create FAILED hr=0x%08X\n", hr); }
        else {
            D3D11_MAPPED_SUBRESOURCE m;
            hr = d11ctx->Map(sb, 0, D3D11_MAP_WRITE, 0, &m);
            if (FAILED(hr)) { log_print("  Map WRITE FAILED hr=0x%08X\n", hr); }
            else {
                memset(m.pData, 0xFF, 16*1024*1024);
                log_print("  Wrote 16 MB CPU->VRAM\n");
                d11ctx->Unmap(sb, 0);
                hr = d11ctx->Map(sb, 0, D3D11_MAP_READ, 0, &m);
                if (FAILED(hr)) { log_print("  Map READ FAILED hr=0x%08X\n", hr); }
                else { log_print("  Readback OK\n"); d11ctx->Unmap(sb, 0); }
            }
            sb->Release();
        }
    }

    // Phase 5: Dynamic buffer with WriteDiscard
    phase = 5;
    log_print("Phase 5: 64 MB dynamic vertex buffer (write-combine)...\n");
    {
        ID3D11Buffer* db = NULL;
        D3D11_BUFFER_DESC bd = {};
        bd.ByteWidth = 64 * 1024 * 1024;
        bd.Usage = D3D11_USAGE_DYNAMIC;
        bd.CPUAccessFlags = D3D11_CPU_ACCESS_WRITE;
        bd.BindFlags = D3D11_BIND_VERTEX_BUFFER;
        hr = d11dev->CreateBuffer(&bd, NULL, &db);
        if (FAILED(hr)) { log_print("  Create 64MB FAILED hr=0x%08X\n", hr); }
        else {
            D3D11_MAPPED_SUBRESOURCE m;
            hr = d11ctx->Map(db, 0, D3D11_MAP_WRITE_DISCARD, 0, &m);
            if (FAILED(hr)) { log_print("  Map FAILED hr=0x%08X\n", hr); }
            else { log_print("  Map OK at %p\n", m.pData); memset(m.pData, 0xAB, 64*1024*1024); log_print("  Wrote 64 MB\n"); d11ctx->Unmap(db, 0); }
            db->Release();
        }
    }

    rtv ? (rtv->Release(), rtv=NULL) : (void)0;
    sc ? (sc->Release(), sc=NULL) : (void)0;

testb:
    // ============ TEST B: D3D12 DEVICE CREATION ============
    log_print("\n========== TEST B: D3D12 Device ==========\n");
    phase = 6;
    {
        ID3D12Device* d12dev = NULL;
        hr = D3D12CreateDevice(nvidiaAdapter, D3D_FEATURE_LEVEL_11_0, __uuidof(ID3D12Device), (void**)&d12dev);
        if (FAILED(hr)) {
            log_print("D3D12CreateDevice FAILED hr=0x%08X\n", hr);
        } else {
            log_print("D3D12 device created OK\n");
            // Get descriptor sizes
            log_print("  RTV descriptor size: %u\n", d12dev->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_RTV));
            log_print("  DSV descriptor size: %u\n", d12dev->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_DSV));
            log_print("  CBV/SRV/UAV descriptor size: %u\n", d12dev->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV));
            d12dev->Release();
        }
    }

    // ============ TEST C: DXGI ADAPTER DETAILS ============
    log_print("\n========== TEST C: Adapter Details ==========\n");
    phase = 7;
    {
        DXGI_ADAPTER_DESC d;
        nvidiaAdapter->GetDesc(&d);
        log_print("Description: %ls\n", d.Description);
        log_print("DeviceId: %04X  Rev: %d\n", d.DeviceId, d.Revision);
        log_print("DedicatedVRAM: %llu MB\n", d.DedicatedVideoMemory/(1024*1024));
        log_print("DedicatedSystem: %llu MB\n", d.DedicatedSystemMemory/(1024*1024));
        log_print("SharedSystem: %llu MB\n", d.SharedSystemMemory/(1024*1024));
    }

    // ============ TEST D: MULTI-ADAPTER CREATE ============
    log_print("\n========== TEST D: Create devices on all adapters (stress PnP) ==========\n");
    phase = 8;
    {
        IDXGIFactory1* f1 = NULL;
        CreateDXGIFactory1(__uuidof(IDXGIFactory1), (void**)&f1);
        if (f1) {
            for (UINT i = 0; ; i++) {
                IDXGIAdapter1* a = NULL;
                hr = f1->EnumAdapters1(i, &a);
                if (hr == DXGI_ERROR_NOT_FOUND) break;
                ID3D11Device* d = NULL;
                ID3D11DeviceContext* c = NULL;
                D3D_FEATURE_LEVEL f;
                hr = D3D11CreateDevice(a, D3D_DRIVER_TYPE_UNKNOWN, NULL, 0, NULL, 0,
                    D3D11_SDK_VERSION, &d, &f, &c);
                log_print("  Adapter %d: %s (hr=0x%08X)\n", i, SUCCEEDED(hr)?"OK":"FAIL", hr);
                if (d) { d->Release(); c->Release(); }
                a->Release();
            }
            f1->Release();
        }
    }

    log_print("\n=== ALL TESTS COMPLETE ===\n");

cleanup:
    if (rtv) rtv->Release();
    if (sc) sc->Release();
    if (d11ctx) d11ctx->Release();
    if (d11dev) d11dev->Release();
    if (nvidiaAdapter) nvidiaAdapter->Release();
    if (factory) factory->Release();
    if (hwnd) DestroyWindow(hwnd);
    if (g_log) fclose(g_log);
    log_print("Test complete. Exit code: %d\n", phase >= 6 ? 0 : 1);
    return phase >= 6 ? 0 : 1;
}
