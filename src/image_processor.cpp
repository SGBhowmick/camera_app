#include <stdint.h>

// Use extern "C" to prevent C++ name mangling, so Dart can find the function.
extern "C" {
    // This attribute makes the function visible to the dynamic library loader.
    __attribute__((visibility("default"))) __attribute__((used))
    void process_image(uint8_t* plane_0, int width, int height) {
        // The camera plugin provides images in YUV420 format.
        // The first plane (plane_0) is the Y plane, which represents Luma (brightness).
        // The next two planes (U and V) represent Chroma (color).

        // To create a greyscale effect, we can simply set all the color data (U and V planes)
        // to a neutral value. A value of 128 represents neutral grey for U and V.
        
        // The U plane starts right after the Y plane. Y plane size = width * height.
        uint8_t* plane_1 = plane_0 + (width * height);
        // The V plane starts right after the U plane. U/V plane size = (width * height) / 4 each.
        uint8_t* plane_2 = plane_1 + (width * height) / 4;

        // Loop through all the pixels in the U and V planes and set them to 128.
        int uv_plane_size = (width * height) / 4;
        for (int i = 0; i < uv_plane_size; ++i) {
            plane_1[i] = 128; // Set U value to neutral
            plane_2[i] = 128; // Set V value to neutral
        }
    }
}