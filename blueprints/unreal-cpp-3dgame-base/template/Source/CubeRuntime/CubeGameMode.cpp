#include "CubeGameMode.h"
#include "CubeCharacter.h"
#include "Engine/Canvas.h"
#include "Kismet/GameplayStatics.h"
#include "Misc/App.h"
#include "CubeSmoke.h"

ACubeGameMode::ACubeGameMode()
{
	DefaultPawnClass = ACubeCharacter::StaticClass();
	HUDClass = ACubeHUD::StaticClass();
}

void ACubeGameMode::StartPlay()
{
	Super::StartPlay();
#if !UE_BUILD_SHIPPING
	if (FParse::Param(FCommandLine::Get(), TEXT("CubeSmoke")))
	{
		StartCubeSmoke(*GetWorld());
	}
#endif
}

void ACubeHUD::DrawHUD()
{
	Super::DrawHUD();
	Elapsed += FApp::GetDeltaTime();
	++Frames;
	if (Elapsed >= 0.5)
	{
		FrameRate = Frames / Elapsed;
		Frames = 0;
		Elapsed = 0.0;
	}
	const bool bPaused = UGameplayStatics::IsGamePaused(this);
	const FLinearColor Ink(0.015f, 0.025f, 0.055f, 0.83f);
	const FLinearColor Accent(0.28f, 0.94f, 0.82f);
	DrawRect(Ink, 20, 20, 170, 36);
	DrawRect(Accent, 20, 20, 3, 36);
	DrawText(FString::Printf(TEXT("%s   %.0f FPS"), bPaused ? TEXT("PAUSED") : TEXT("LIVE"), FrameRate),
	         Accent, 35, 29, nullptr, 1.3f);
	const float MidX = Canvas->ClipX * 0.5f;
	const float MidY = Canvas->ClipY * 0.5f;
	DrawRect(FLinearColor::White, MidX - 1, MidY - 1, 3, 3);
	DrawRect(Ink, 20, Canvas->ClipY - 52, 460, 32);
	DrawText(TEXT("WASD  Move      Mouse  Look      Space  Jump      P  Pause / resume      R  Reset"),
	         FLinearColor::White, 32, Canvas->ClipY - 43);
}
