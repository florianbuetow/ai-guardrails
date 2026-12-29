#pragma once

#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "GameFramework/HUD.h"
#include "CubeGameMode.generated.h"

UCLASS()
class CUBERUNTIME_API ACubeGameMode : public AGameModeBase
{
	GENERATED_BODY()

  public:
	ACubeGameMode();
	virtual void StartPlay() override;
};

UCLASS()
class CUBERUNTIME_API ACubeHUD : public AHUD
{
	GENERATED_BODY()

  public:
	virtual void DrawHUD() override;

  private:
	double Elapsed = 0.0;
	int32 Frames = 0;
	double FrameRate = 0.0;
};
