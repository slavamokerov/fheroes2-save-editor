// libFuzzer harness: parse arbitrary bytes as a fheroes2 save. Save files
// are untrusted binary input, so the fh2core parser is fuzzed. Built with
// clang (libFuzzer): see CMakeLists FH2_FUZZ and the CI fuzz job.

#include <cstddef>
#include <cstdint>
#include <vector>

#include "savefile.h"

extern "C" int LLVMFuzzerTestOneInput( const uint8_t * data, size_t size )
{
    std::vector<uint8_t> bytes( data, data + size );
    try {
        ( void )fh2::SaveFile::loadFromBytes( "fuzz", bytes );
    } catch ( ... ) {
        // loadFromBytes throws on malformed input by design; a fuzzer must
        // never let exceptions escape into the libFuzzer runtime.
    }
    return 0;
}
