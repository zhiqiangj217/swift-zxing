#ifndef SWIFT_ZXING_CZXING_H
#define SWIFT_ZXING_CZXING_H

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct swift_zxing_image swift_zxing_image;
typedef struct swift_zxing_results swift_zxing_results;

swift_zxing_image *swift_zxing_encode_text(
    const uint8_t *data,
    int length,
    uint32_t format,
    int error_correction_level,
    int scale,
    bool add_quiet_zone
);

swift_zxing_image *swift_zxing_encode_bytes(
    const uint8_t *data,
    int length,
    uint32_t format,
    int error_correction_level,
    int scale,
    bool add_quiet_zone
);

void swift_zxing_image_delete(swift_zxing_image *image);
const uint8_t *swift_zxing_image_data(const swift_zxing_image *image);
int swift_zxing_image_width(const swift_zxing_image *image);
int swift_zxing_image_height(const swift_zxing_image *image);
uint32_t swift_zxing_image_format(const swift_zxing_image *image);

swift_zxing_results *swift_zxing_read(
    const uint8_t *data,
    int length,
    int width,
    int height,
    int row_stride,
    int pixel_stride,
    uint32_t pixel_format,
    const uint32_t *formats,
    int format_count,
    bool try_harder,
    bool try_rotate,
    bool try_invert,
    bool try_downscale,
    bool is_pure,
    bool return_errors,
    int max_symbols,
    int text_mode
);

void swift_zxing_results_delete(swift_zxing_results *results);
int swift_zxing_results_count(const swift_zxing_results *results);
uint32_t swift_zxing_result_format(const swift_zxing_results *results, int index);
uint32_t swift_zxing_result_symbology(const swift_zxing_results *results, int index);
const uint8_t *swift_zxing_result_text(const swift_zxing_results *results, int index);
int swift_zxing_result_text_length(const swift_zxing_results *results, int index);
const uint8_t *swift_zxing_result_bytes(const swift_zxing_results *results, int index);
int swift_zxing_result_bytes_length(const swift_zxing_results *results, int index);
int swift_zxing_result_point_x(const swift_zxing_results *results, int index, int corner);
int swift_zxing_result_point_y(const swift_zxing_results *results, int index, int corner);
int swift_zxing_result_orientation(const swift_zxing_results *results, int index);
bool swift_zxing_result_is_mirrored(const swift_zxing_results *results, int index);
bool swift_zxing_result_is_inverted(const swift_zxing_results *results, int index);
int swift_zxing_result_content_type(const swift_zxing_results *results, int index);
const uint8_t *swift_zxing_result_symbology_identifier(
    const swift_zxing_results *results,
    int index
);
int swift_zxing_result_symbology_identifier_length(
    const swift_zxing_results *results,
    int index
);
int swift_zxing_result_error_type(const swift_zxing_results *results, int index);
const uint8_t *swift_zxing_result_error_message(const swift_zxing_results *results, int index);
int swift_zxing_result_error_message_length(const swift_zxing_results *results, int index);

const char *swift_zxing_last_error(void);
const char *swift_zxing_version(void);

#ifdef __cplusplus
}
#endif

#endif
