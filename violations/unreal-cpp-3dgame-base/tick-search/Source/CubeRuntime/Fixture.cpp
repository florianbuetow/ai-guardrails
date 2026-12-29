#include "Kismet/GameplayStatics.h"
#include "GameFramework/Actor.h"

struct FActorSearch
{
	UWorld *World;
	void Tick(float DeltaSeconds);
};

void FActorSearch::Tick(float)
{
	TArray<AActor *> Actors;
	UGameplayStatics::GetAllActorsOfClass(World, AActor::StaticClass(), Actors);
}
