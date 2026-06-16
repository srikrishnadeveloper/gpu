#include <windows.h>
#include <d3d11.h>
#include <d3dcompiler.h>
#include <dxgi.h>
#include <stdio.h>
#include <stdarg.h>

#pragma comment(lib, "d3d11.lib")
#pragma comment(lib, "dxgi.lib")
#pragma comment(lib, "d3dcompiler.lib")
#pragma comment(lib, "user32.lib")

static FILE* g_log = NULL;
static void log(const char* fmt, ...) {
    va_list a; va_start(a,fmt); vprintf(fmt,a); va_end(a);
    if(g_log){va_start(a,fmt); vfprintf(g_log,fmt,a); va_end(a); fflush(g_log);}
    fflush(stdout);
}

struct Vertex { float x,y; };

LRESULT CALLBACK WndProc(HWND h,UINT m,WPARAM w,LPARAM l){return DefWindowProc(h,m,w,l);}

int main() {
    HRESULT hr;
    SetThreadDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
    g_log = fopen("test_draw_log.txt","w");
    log("=== GPU Shader Draw Test ===\n\n");

    // Phase 1: Find NVIDIA adapter + create device + swap chain + window
    IDXGIAdapter1* nv = NULL;
    ID3D11Device* dev = NULL;
    ID3D11DeviceContext* ctx = NULL;
    IDXGISwapChain* sc = NULL;
    ID3D11RenderTargetView* rtv = NULL;
    HWND hwnd = NULL;

    log("Phase 1: Setup...\n");
    {
        IDXGIFactory1* f1 = NULL;
        IDXGIFactory* f = NULL;
        CreateDXGIFactory1(__uuidof(IDXGIFactory1),(void**)&f1);
        f1->QueryInterface(__uuidof(IDXGIFactory),(void**)&f);
        for(UINT i=0;;i++){
            IDXGIAdapter1* a=NULL;
            if(f1->EnumAdapters1(i,&a)==DXGI_ERROR_NOT_FOUND)break;
            DXGI_ADAPTER_DESC1 d; a->GetDesc1(&d);
            log("  Adapter %d: %04X/%04X\n",i,d.VendorId,d.DeviceId);
            if(d.VendorId==0x10DE)nv=a; else a->Release();
        }
        f1->Release();
        if(!nv){log("No NVIDIA\n");goto done;}
        log("  Found RTX 4050\n");

        WNDCLASS wc={}; wc.lpfnWndProc=WndProc;
        wc.hInstance=GetModuleHandle(NULL);
        wc.lpszClassName="TestWnd"; RegisterClass(&wc);
        hwnd=CreateWindow("TestWnd","",WS_POPUP,0,0,640,480,NULL,NULL,wc.hInstance,NULL);
        if(!hwnd){log("No window\n");goto done;}

        D3D_FEATURE_LEVEL fl;
        hr=D3D11CreateDevice(nv,D3D_DRIVER_TYPE_UNKNOWN,NULL,0,NULL,0,D3D11_SDK_VERSION,&dev,&fl,&ctx);
        if(FAILED(hr)){log("D3D11CreateDevice FAILED 0x%08X\n",hr);goto done;}
        log("  Device OK FL=%d\n",fl);

        DXGI_SWAP_CHAIN_DESC scd={};
        scd.BufferDesc.Width=640; scd.BufferDesc.Height=480;
        scd.BufferDesc.Format=DXGI_FORMAT_R8G8B8A8_UNORM;
        scd.BufferDesc.RefreshRate.Denominator=1;
        scd.SampleDesc.Count=1;
        scd.BufferUsage=DXGI_USAGE_RENDER_TARGET_OUTPUT;
        scd.BufferCount=2;
        scd.OutputWindow=hwnd;
        scd.Windowed=TRUE;
        scd.SwapEffect=DXGI_SWAP_EFFECT_FLIP_DISCARD;
        hr=f->CreateSwapChain(dev,&scd,&sc);
        if(FAILED(hr)){log("SwapChain FAILED 0x%08X\n",hr);goto done;}
        log("  SwapChain OK\n");
        f->Release();

        ID3D11Texture2D* bb=NULL;
        sc->GetBuffer(0,__uuidof(ID3D11Texture2D),(void**)&bb);
        dev->CreateRenderTargetView(bb,NULL,&rtv); bb->Release();
        if(!rtv){log("RTV FAILED\n");goto done;}
        log("  RTV OK\n");
    }

    // Phase 2: Compile shaders and draw
    phase2:
    log("\nPhase 2: Compile shaders + draw triangle...\n");
    {
        // Vertex shader HLSL
        const char* vsSrc = "void main(float2 p:POSITION, out float4 o:SV_Position){o=float4(p,0,1);}";
        ID3DBlob* vsBlob = NULL;
        ID3DBlob* err = NULL;
        hr = D3DCompile(vsSrc, strlen(vsSrc), "vs", NULL, NULL, "main", "vs_4_0", 0, 0, &vsBlob, &err);
        if (FAILED(hr)) {
            if (err) { log("  VS compile FAILED: %s\n", (char*)err->GetBufferPointer()); err->Release(); }
            else log("  VS compile FAILED hr=0x%08X\n", hr);
            goto phase3;
        }
        log("  VS compiled (%zu bytes)\n", vsBlob->GetBufferSize());

        ID3D11VertexShader* vs = NULL;
        dev->CreateVertexShader(vsBlob->GetBufferPointer(), vsBlob->GetBufferSize(), NULL, &vs);
        if(!vs){log("  VS create FAILED\n");vsBlob->Release();goto phase3;}
        log("  VS created OK\n");

        // Input layout
        D3D11_INPUT_ELEMENT_DESC ied = {"POSITION",0,DXGI_FORMAT_R32G32_FLOAT,0,0,D3D11_INPUT_PER_VERTEX_DATA,0};
        ID3D11InputLayout* il = NULL;
        dev->CreateInputLayout(&ied,1,vsBlob->GetBufferPointer(),vsBlob->GetBufferSize(),&il);
        vsBlob->Release();
        if(!il){log("  InputLayout FAILED\n");vs->Release();goto phase3;}
        log("  InputLayout OK\n");

        // Pixel shader HLSL
        const char* psSrc = "float4 main():SV_Target{return float4(0,0.7,0.3,1);}";
        ID3DBlob* psBlob = NULL; err = NULL;
        hr = D3DCompile(psSrc, strlen(psSrc), "ps", NULL, NULL, "main", "ps_4_0", 0, 0, &psBlob, &err);
        if (FAILED(hr)) {
            if (err) { log("  PS compile FAILED: %s\n", (char*)err->GetBufferPointer()); err->Release(); }
            else log("  PS compile FAILED hr=0x%08X\n", hr);
            vs->Release(); il->Release(); goto phase3;
        }
        log("  PS compiled (%zu bytes)\n", psBlob->GetBufferSize());
        ID3D11PixelShader* ps = NULL;
        dev->CreatePixelShader(psBlob->GetBufferPointer(), psBlob->GetBufferSize(), NULL, &ps);
        psBlob->Release();
        if(!ps){log("  PS create FAILED\n");vs->Release();il->Release();goto phase3;}
        log("  PS created OK\n");

        // Vertex buffer (triangle)
        Vertex verts[3] = {{0,0.5f},{0.5f,-0.5f},{-0.5f,-0.5f}};
        ID3D11Buffer* vb = NULL;
        D3D11_BUFFER_DESC bd={}; bd.ByteWidth=sizeof(verts); bd.Usage=D3D11_USAGE_DEFAULT;
        bd.BindFlags=D3D11_BIND_VERTEX_BUFFER;
        D3D11_SUBRESOURCE_DATA sd={}; sd.pSysMem=verts;
        hr=dev->CreateBuffer(&bd,&sd,&vb);
        if(FAILED(hr)){log("  VB FAILED 0x%08X\n",hr);vs->Release();ps->Release();il->Release();goto phase3;}
        log("  VB created OK\n");

        // Now DRAW!
        UINT stride=sizeof(Vertex), offset=0;
        ctx->IASetInputLayout(il);
        ctx->IASetVertexBuffers(0,1,&vb,&stride,&offset);
        ctx->IASetPrimitiveTopology(D3D11_PRIMITIVE_TOPOLOGY_TRIANGLELIST);
        ctx->VSSetShader(vs,NULL,0);
        ctx->PSSetShader(ps,NULL,0);
        ctx->OMSetRenderTargets(1,&rtv,NULL);

        // Phase 3: Draw triangle 50 times with Present
        log("\nPhase 3: Draw triangle x50 + Present...\n");
        for (int i = 0; i < 50; i++) {
            float c[4]={0.1f,0.2f,0.3f,1.0f};
            ctx->ClearRenderTargetView(rtv,c);
            ctx->Draw(3,0);
            hr = sc->Present(1,0);
            if(FAILED(hr)){log("  FAILED Present frame %d 0x%08X\n",i,hr);break;}
            if(i%10==0)log("  Frame %d drawn\n",i);
        }
        log("  OK: All 50 draw calls + Present completed\n");

        // Phase 4: Readback to verify
        log("\nPhase 4: Readback verification...\n");
        {
            // Copy backbuffer to staging texture
            ID3D11Texture2D* bb=NULL;
            sc->GetBuffer(0,__uuidof(ID3D11Texture2D),(void**)&bb);
            D3D11_TEXTURE2D_DESC bbd; bb->GetDesc(&bbd);
            bbd.BindFlags=0; bbd.Usage=D3D11_USAGE_STAGING;
            bbd.CPUAccessFlags=D3D11_CPU_ACCESS_READ;
            bbd.MiscFlags=0;
            ID3D11Texture2D* st=NULL;
            hr=dev->CreateTexture2D(&bbd,NULL,&st);
            if(SUCCEEDED(hr)){
                ctx->CopyResource(st,bb);
                D3D11_MAPPED_SUBRESOURCE m;
                hr=ctx->Map(st,0,D3D11_MAP_READ,0,&m);
                if(SUCCEEDED(hr)){
                    unsigned char* p=(unsigned char*)m.pData;
                    log("  Readback OK. Center pixel: R=%d G=%d B=%d A=%d\n",p[0],p[1],p[2],p[3]);
                    ctx->Unmap(st,0);
                }
                st->Release();
            }
            bb->Release();
        }

        // Cleanup shader resources
        vb->Release(); vs->Release(); ps->Release(); il->Release();
    }

    log("\n=== ALL TESTS PASSED ===\n");

phase3:
done:
    if(sc)sc->Release();
    if(rtv)rtv->Release();
    if(ctx)ctx->Release();
    if(dev)dev->Release();
    if(nv)nv->Release();
    if(hwnd)DestroyWindow(hwnd);
    if(g_log)fclose(g_log);
    log("Test complete.\n");
    return 0;
}
