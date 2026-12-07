#include "backend/api/BackendTypes.h"
#include <cstdint>


#include <core/Common.cuh>


/* == AUTO HEADER GENERATOR - DO NOT EDIT THIS LINE OR ANYTHING BELOW THIS LINE == */



void engine_blit_view(
    std::string     buffer_key,
    TorchTensorView render_buffer,
    TorchTensorView render_depth,
    TorchTensorView render_alpha,
    bool            alpha_is_transmittance,
    int             view_camera_model,
    std::string     distortion,
    TorchTensorView view_intrins,
    TorchTensorView view_viewmat,
    TorchTensorView view_dist_coeffs,
    bool            show_training_cameras,
    bool            show_overlay,
    float           grid_dist,
    float           grid_target_x,
    float           grid_target_y,
    float           grid_target_z,
    TorchTensorView out_rgb);
