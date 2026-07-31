#include "CZXing.h"

#include "Barcode.h"
#include "BarcodeFormat.h"
#include "CreateBarcode.h"
#include "ImageView.h"
#include "ReadBarcode.h"
#include "ReaderOptions.h"
#include "WriteBarcode.h"

#include <cstdint>
#include <exception>
#include <memory>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

struct swift_zxing_image {
    ZXing::Image value;

    explicit swift_zxing_image(ZXing::Image image) : value(std::move(image)) {}
};

struct swift_zxing_observation {
    uint32_t format;
    uint32_t symbology;
    std::string text;
    std::vector<uint8_t> bytes;
    ZXing::Position position;
    int orientation;
    bool is_mirrored;
    bool is_inverted;
    int content_type;
    std::string symbology_identifier;
    int error_type;
    std::string error_message;
};

struct swift_zxing_results {
    std::vector<swift_zxing_observation> values;
};

static thread_local std::string last_error;

static ZXing::BarcodeFormat barcode_format(uint32_t value)
{
    return static_cast<ZXing::BarcodeFormat>(value);
}

static ZXing::ImageFormat image_format(uint32_t value)
{
    const auto format = static_cast<ZXing::ImageFormat>(value);
    switch (format) {
    case ZXing::ImageFormat::Lum:
    case ZXing::ImageFormat::LumA:
    case ZXing::ImageFormat::RGB:
    case ZXing::ImageFormat::BGR:
    case ZXing::ImageFormat::RGBA:
    case ZXing::ImageFormat::ARGB:
    case ZXing::ImageFormat::BGRA:
    case ZXing::ImageFormat::ABGR:
        return format;
    default:
        throw std::invalid_argument("Unsupported image pixel format.");
    }
}

static std::string creator_options(int error_correction_level)
{
    if (error_correction_level == -1)
        return {};
    if (error_correction_level < 0 || error_correction_level > 8)
        throw std::invalid_argument("Error-correction level must be between 0 and 8.");
    return "ecLevel=" + std::to_string(error_correction_level);
}

static swift_zxing_image *write_barcode(
    ZXing::Barcode barcode,
    int scale,
    bool add_quiet_zone
)
{
    if (!barcode.isValid())
        throw std::invalid_argument("ZXing could not encode the barcode payload.");
    if (scale <= 0)
        throw std::invalid_argument("Barcode scale must be greater than zero.");

    auto options = ZXing::WriterOptions();
    options.scale(scale).addQuietZones(add_quiet_zone);
    auto image = ZXing::WriteBarcodeToImage(barcode, options);
    if (!image.data() || image.width() <= 0 || image.height() <= 0)
        throw std::runtime_error("ZXing returned an empty barcode image.");
    return new swift_zxing_image(std::move(image));
}

static const swift_zxing_observation *observation_at(
    const swift_zxing_results *results,
    int index
)
{
    if (!results || index < 0 || index >= static_cast<int>(results->values.size()))
        return nullptr;
    return &results->values[index];
}

static const uint8_t *string_data(const std::string *value)
{
    return value ? reinterpret_cast<const uint8_t *>(value->data()) : nullptr;
}

extern "C" {

swift_zxing_image *swift_zxing_encode_text(
    const uint8_t *data,
    int length,
    uint32_t format,
    int error_correction_level,
    int scale,
    bool add_quiet_zone
)
{
    last_error.clear();
    try {
        if (!data || length <= 0)
            throw std::invalid_argument("Barcode payload must not be empty.");
        const auto options = ZXing::CreatorOptions(
            barcode_format(format),
            creator_options(error_correction_level)
        );
        return write_barcode(
            ZXing::CreateBarcodeFromText(
                std::string_view(reinterpret_cast<const char *>(data), static_cast<size_t>(length)),
                options
            ),
            scale,
            add_quiet_zone
        );
    } catch (const std::exception &error) {
        last_error = error.what();
    } catch (...) {
        last_error = "Unknown ZXing barcode encoding error.";
    }
    return nullptr;
}

swift_zxing_image *swift_zxing_encode_bytes(
    const uint8_t *data,
    int length,
    uint32_t format,
    int error_correction_level,
    int scale,
    bool add_quiet_zone
)
{
    last_error.clear();
    try {
        if (!data || length <= 0)
            throw std::invalid_argument("Barcode payload must not be empty.");
        const auto options = ZXing::CreatorOptions(
            barcode_format(format),
            creator_options(error_correction_level)
        );
        return write_barcode(
            ZXing::CreateBarcodeFromBytes(data, length, options),
            scale,
            add_quiet_zone
        );
    } catch (const std::exception &error) {
        last_error = error.what();
    } catch (...) {
        last_error = "Unknown ZXing barcode encoding error.";
    }
    return nullptr;
}

void swift_zxing_image_delete(swift_zxing_image *image)
{
    delete image;
}

const uint8_t *swift_zxing_image_data(const swift_zxing_image *image)
{
    return image ? image->value.data() : nullptr;
}

int swift_zxing_image_width(const swift_zxing_image *image)
{
    return image ? image->value.width() : 0;
}

int swift_zxing_image_height(const swift_zxing_image *image)
{
    return image ? image->value.height() : 0;
}

uint32_t swift_zxing_image_format(const swift_zxing_image *image)
{
    return image ? static_cast<uint32_t>(image->value.format()) : 0;
}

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
)
{
    last_error.clear();
    try {
        if (!data || length <= 0)
            throw std::invalid_argument("Barcode image data must not be empty.");
        if (format_count < 0 || (format_count > 0 && !formats))
            throw std::invalid_argument("Barcode format list is invalid.");
        if (max_symbols < 1 || max_symbols > 255)
            throw std::invalid_argument("Maximum symbol count must be between 1 and 255.");
        if (text_mode < static_cast<int>(ZXing::TextMode::Plain)
            || text_mode > static_cast<int>(ZXing::TextMode::HexECI))
            throw std::invalid_argument("Barcode text mode is invalid.");

        ZXing::ReaderOptions options;
        options.tryHarder(try_harder)
            .tryRotate(try_rotate)
            .tryInvert(try_invert)
            .tryDownscale(try_downscale)
            .isPure(is_pure)
            .returnErrors(return_errors)
            .maxNumberOfSymbols(static_cast<uint8_t>(max_symbols))
            .textMode(static_cast<ZXing::TextMode>(text_mode));

        if (format_count > 0) {
            std::vector<ZXing::BarcodeFormat> requested_formats;
            requested_formats.reserve(static_cast<size_t>(format_count));
            for (int index = 0; index < format_count; ++index)
                requested_formats.push_back(barcode_format(formats[index]));
            options.formats(ZXing::BarcodeFormats(std::move(requested_formats)));
        }

        const ZXing::ImageView image(
            data,
            length,
            width,
            height,
            image_format(pixel_format),
            row_stride,
            pixel_stride
        );
        auto output = std::make_unique<swift_zxing_results>();
        for (const auto &barcode : ZXing::ReadBarcodes(image, options)) {
            const auto error = barcode.error();
            output->values.push_back({
                static_cast<uint32_t>(barcode.format()),
                static_cast<uint32_t>(barcode.symbology()),
                barcode.text(),
                barcode.bytes(),
                barcode.position(),
                barcode.orientation(),
                barcode.isMirrored(),
                barcode.isInverted(),
                static_cast<int>(barcode.contentType()),
                barcode.symbologyIdentifier(),
                static_cast<int>(error.type()),
                ZXing::ToString(error)
            });
        }
        return output.release();
    } catch (const std::exception &error) {
        last_error = error.what();
    } catch (...) {
        last_error = "Unknown ZXing barcode reading error.";
    }
    return nullptr;
}

void swift_zxing_results_delete(swift_zxing_results *results)
{
    delete results;
}

int swift_zxing_results_count(const swift_zxing_results *results)
{
    return results ? static_cast<int>(results->values.size()) : 0;
}

uint32_t swift_zxing_result_format(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value ? value->format : 0;
}

uint32_t swift_zxing_result_symbology(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value ? value->symbology : 0;
}

const uint8_t *swift_zxing_result_text(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value ? string_data(&value->text) : nullptr;
}

int swift_zxing_result_text_length(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value ? static_cast<int>(value->text.size()) : 0;
}

const uint8_t *swift_zxing_result_bytes(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value ? value->bytes.data() : nullptr;
}

int swift_zxing_result_bytes_length(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value ? static_cast<int>(value->bytes.size()) : 0;
}

int swift_zxing_result_point_x(const swift_zxing_results *results, int index, int corner)
{
    const auto *value = observation_at(results, index);
    return value && corner >= 0 && corner < 4 ? value->position[corner].x : 0;
}

int swift_zxing_result_point_y(const swift_zxing_results *results, int index, int corner)
{
    const auto *value = observation_at(results, index);
    return value && corner >= 0 && corner < 4 ? value->position[corner].y : 0;
}

int swift_zxing_result_orientation(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value ? value->orientation : 0;
}

bool swift_zxing_result_is_mirrored(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value && value->is_mirrored;
}

bool swift_zxing_result_is_inverted(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value && value->is_inverted;
}

int swift_zxing_result_content_type(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value ? value->content_type : 0;
}

const uint8_t *swift_zxing_result_symbology_identifier(
    const swift_zxing_results *results,
    int index
)
{
    const auto *value = observation_at(results, index);
    return value ? string_data(&value->symbology_identifier) : nullptr;
}

int swift_zxing_result_symbology_identifier_length(
    const swift_zxing_results *results,
    int index
)
{
    const auto *value = observation_at(results, index);
    return value ? static_cast<int>(value->symbology_identifier.size()) : 0;
}

int swift_zxing_result_error_type(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value ? value->error_type : 0;
}

const uint8_t *swift_zxing_result_error_message(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value ? string_data(&value->error_message) : nullptr;
}

int swift_zxing_result_error_message_length(const swift_zxing_results *results, int index)
{
    const auto *value = observation_at(results, index);
    return value ? static_cast<int>(value->error_message.size()) : 0;
}

const char *swift_zxing_last_error(void)
{
    return last_error.empty() ? nullptr : last_error.c_str();
}

const char *swift_zxing_version(void)
{
    return ZXING_VERSION_STR;
}

} // extern "C"
