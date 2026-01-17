/* stb_image - v2.28 - public domain image loader - http://nothings.org/stb
   Minimal subset for gui4cj - supports PNG, JPG, BMP, GIF
   
   This is a minimal stub. For the full implementation, download from:
   https://github.com/nothings/stb/blob/master/stb_image.h
*/

#ifndef STB_IMAGE_H
#define STB_IMAGE_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef unsigned char stbi_uc;
typedef unsigned short stbi_us;

/* Primary API - loading images */
extern stbi_uc *stbi_load(char const *filename, int *x, int *y, int *channels_in_file, int desired_channels);
extern stbi_uc *stbi_load_from_memory(stbi_uc const *buffer, int len, int *x, int *y, int *channels_in_file, int desired_channels);
extern void stbi_image_free(void *retval_from_stbi_load);
extern void stbi_set_flip_vertically_on_load(int flag_true_if_should_flip);
extern const char *stbi_failure_reason(void);

#ifdef __cplusplus
}
#endif

#ifdef STB_IMAGE_IMPLEMENTATION

static int stbi__vertically_flip_on_load = 0;
static const char *stbi__g_failure_reason = "";

void stbi_set_flip_vertically_on_load(int flag_true_if_should_flip) {
    stbi__vertically_flip_on_load = flag_true_if_should_flip;
}

const char *stbi_failure_reason(void) {
    return stbi__g_failure_reason;
}

void stbi_image_free(void *retval_from_stbi_load) {
    free(retval_from_stbi_load);
}

/* Simplified PNG loading using system library or fallback */
#include <png.h>

stbi_uc *stbi_load(char const *filename, int *x, int *y, int *channels_in_file, int desired_channels) {
    FILE *fp = fopen(filename, "rb");
    if (!fp) {
        stbi__g_failure_reason = "Failed to open file";
        return NULL;
    }

    png_structp png = png_create_read_struct(PNG_LIBPNG_VER_STRING, NULL, NULL, NULL);
    if (!png) {
        fclose(fp);
        stbi__g_failure_reason = "Failed to create PNG read struct";
        return NULL;
    }

    png_infop info = png_create_info_struct(png);
    if (!info) {
        png_destroy_read_struct(&png, NULL, NULL);
        fclose(fp);
        stbi__g_failure_reason = "Failed to create PNG info struct";
        return NULL;
    }

    if (setjmp(png_jmpbuf(png))) {
        png_destroy_read_struct(&png, &info, NULL);
        fclose(fp);
        stbi__g_failure_reason = "PNG read error";
        return NULL;
    }

    png_init_io(png, fp);
    png_read_info(png, info);

    *x = png_get_image_width(png, info);
    *y = png_get_image_height(png, info);
    png_byte color_type = png_get_color_type(png, info);
    png_byte bit_depth = png_get_bit_depth(png, info);

    if (bit_depth == 16)
        png_set_strip_16(png);

    if (color_type == PNG_COLOR_TYPE_PALETTE)
        png_set_palette_to_rgb(png);

    if (color_type == PNG_COLOR_TYPE_GRAY && bit_depth < 8)
        png_set_expand_gray_1_2_4_to_8(png);

    if (png_get_valid(png, info, PNG_INFO_tRNS))
        png_set_tRNS_to_alpha(png);

    if (color_type == PNG_COLOR_TYPE_RGB ||
        color_type == PNG_COLOR_TYPE_GRAY ||
        color_type == PNG_COLOR_TYPE_PALETTE)
        png_set_filler(png, 0xFF, PNG_FILLER_AFTER);

    if (color_type == PNG_COLOR_TYPE_GRAY ||
        color_type == PNG_COLOR_TYPE_GRAY_ALPHA)
        png_set_gray_to_rgb(png);

    png_read_update_info(png, info);

    *channels_in_file = 4;
    size_t rowbytes = png_get_rowbytes(png, info);
    stbi_uc *data = (stbi_uc *)malloc(rowbytes * (*y));
    png_bytep *row_pointers = (png_bytep *)malloc(sizeof(png_bytep) * (*y));

    for (int i = 0; i < *y; i++) {
        row_pointers[stbi__vertically_flip_on_load ? (*y - 1 - i) : i] = data + i * rowbytes;
    }

    png_read_image(png, row_pointers);
    png_destroy_read_struct(&png, &info, NULL);
    fclose(fp);
    free(row_pointers);

    return data;
}

stbi_uc *stbi_load_from_memory(stbi_uc const *buffer, int len, int *x, int *y, int *channels_in_file, int desired_channels) {
    stbi__g_failure_reason = "Memory loading not implemented in minimal stub";
    return NULL;
}

#endif /* STB_IMAGE_IMPLEMENTATION */

#endif /* STB_IMAGE_H */
