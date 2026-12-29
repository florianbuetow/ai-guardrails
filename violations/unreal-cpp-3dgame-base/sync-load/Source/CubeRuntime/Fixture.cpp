#include "Engine/StaticMesh.h"
#include "UObject/SoftObjectPtr.h"

UStaticMesh *LoadMesh(TSoftObjectPtr<UStaticMesh> Mesh)
{
	return Mesh.LoadSynchronous();
}
