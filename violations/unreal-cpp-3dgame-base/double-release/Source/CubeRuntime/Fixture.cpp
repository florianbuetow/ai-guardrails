#include <cstdlib>

void ReleaseTwice(void *Pointer)
{
	std::free(Pointer);
	std::free(Pointer);
}
