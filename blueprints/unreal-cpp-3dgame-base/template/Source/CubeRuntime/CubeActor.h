#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "CubeActor.generated.h"

UCLASS()
class CUBERUNTIME_API ACubeActor : public AActor
{
	GENERATED_BODY()

  public:
	ACubeActor();
	virtual void Tick(float DeltaSeconds) override;

	UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Cube")
	TObjectPtr<UStaticMeshComponent> CubeMesh;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Cube", meta = (Units = "deg/s"))
	double DegreesPerSecond = 36.0;

	static FQuat StepRotation(double Rate, double Seconds);
};
