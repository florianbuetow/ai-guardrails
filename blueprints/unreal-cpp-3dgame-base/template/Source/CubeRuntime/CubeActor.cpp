#include "CubeActor.h"
#include "Components/StaticMeshComponent.h"

ACubeActor::ACubeActor()
{
	PrimaryActorTick.bCanEverTick = true;
	CubeMesh = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("CubeMesh"));
	SetRootComponent(CubeMesh);
	CubeMesh->SetMobility(EComponentMobility::Movable);
	CubeMesh->SetCollisionProfileName(TEXT("BlockAllDynamic"));
}

FQuat ACubeActor::StepRotation(double Rate, double Seconds)
{
	const FVector SpinAxis = FVector(0.35, 0.6, 1.0).GetSafeNormal();
	return FQuat(SpinAxis, FMath::DegreesToRadians(Rate * Seconds));
}

void ACubeActor::Tick(float DeltaSeconds)
{
	Super::Tick(DeltaSeconds);
	AddActorLocalRotation(StepRotation(DegreesPerSecond, DeltaSeconds));
}
