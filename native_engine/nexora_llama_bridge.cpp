#include <atomic>
#include <cstdint>
#include <cstring>
#include <string>

#ifdef NEXORA_HAS_LLAMA_CPP
#include "llama.h"
#endif

// C-ABI contract consumed by Flutter FFI (dart:ffi) or Android JNI.
// Guarantees: no silent cloud fallback, strict RAM/unload lifecycle.
extern "C" {

struct NexoraEngineState {
    bool loaded = false;
    int32_t context_length = 0;
    int32_t n_threads = 4;
    bool gpu_offload = false;
    std::string model_path;
#ifdef NEXORA_HAS_LLAMA_CPP
    llama_model* model = nullptr;
    llama_context* ctx = nullptr;
#endif
};

static NexoraEngineState g_state;
static std::atomic<bool> g_cancel_requested{false};

int32_t nexora_engine_has_llama_cpp() {
#ifdef NEXORA_HAS_LLAMA_CPP
    return 1;
#else
    return 0;
#endif
}

int32_t nexora_engine_load(const char* model_path, int32_t context_length, int32_t n_threads, int32_t gpu_layers) {
    if (model_path == nullptr || std::strlen(model_path) == 0) {
        return -1; // invalid path
    }
    if (g_state.loaded) {
        // Safe unload before replacing active model.
        g_state.loaded = false;
#ifdef NEXORA_HAS_LLAMA_CPP
        if (g_state.ctx) { llama_free(g_state.ctx); g_state.ctx = nullptr; }
        if (g_state.model) { llama_free_model(g_state.model); g_state.model = nullptr; }
#endif
    }

    g_state.model_path = model_path;
    g_state.context_length = context_length > 0 ? context_length : 4096;
    g_state.n_threads = n_threads > 0 ? n_threads : 4;
    g_state.gpu_offload = gpu_layers > 0;

#ifdef NEXORA_HAS_LLAMA_CPP
    llama_backend_init();
    llama_model_params mparams = llama_model_default_params();
    mparams.n_gpu_layers = gpu_layers;
    g_state.model = llama_load_model_from_file(model_path, mparams);
    if (!g_state.model) return -2;

    llama_context_params cparams = llama_context_default_params();
    cparams.n_ctx = static_cast<uint32_t>(g_state.context_length);
    cparams.n_threads = static_cast<uint32_t>(g_state.n_threads);
    g_state.ctx = llama_new_context_with_model(g_state.model, cparams);
    if (!g_state.ctx) {
        llama_free_model(g_state.model);
        g_state.model = nullptr;
        return -3;
    }
    g_state.loaded = true;
    return 0;
#else
    // Compiled without vendored llama.cpp checkout; report clearly so UI never fakes inference.
    return -100;
#endif
}

void nexora_engine_cancel() {
    g_cancel_requested.store(true);
}

int32_t nexora_engine_unload() {
#ifdef NEXORA_HAS_LLAMA_CPP
    if (g_state.ctx) { llama_free(g_state.ctx); g_state.ctx = nullptr; }
    if (g_state.model) { llama_free_model(g_state.model); g_state.model = nullptr; }
    llama_backend_free();
#endif
    g_state.loaded = false;
    g_state.model_path.clear();
    g_cancel_requested.store(false);
    return 0;
}

int32_t nexora_engine_is_loaded() {
    return g_state.loaded ? 1 : 0;
}

} // extern "C"
