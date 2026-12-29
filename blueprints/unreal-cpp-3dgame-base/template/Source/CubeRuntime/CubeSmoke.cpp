#include "CubeSmoke.h"

#if !UE_BUILD_SHIPPING
#include "Components/StaticMeshComponent.h"
#include "CubeActor.h"
#include "CubeCharacter.h"
#include "CubeGameMode.h"
#include "Engine/StaticMesh.h"
#include "Engine/World.h"
#include "EngineUtils.h"
#include "GameFramework/PlayerController.h"
#include "InputKeyEventArgs.h"
#include "TimerManager.h"
#include "UnrealClient.h"

namespace
{
void RunCubeProbe(UWorld &World)
{
	FString Filename;
	if (!FParse::Value(FCommandLine::Get(), TEXT("CubeScreenshot="), Filename) || Filename.IsEmpty())
	{
		UE_LOG(LogTemp, Fatal, TEXT("CubeSmoke requires -CubeScreenshot=<fresh PNG path>"));
		return;
	}
	APlayerController *Player = World.GetFirstPlayerController();
	TActorIterator<ACubeActor> Cubes(&World);
	if (!Player || !Player->GetPawn<ACubeCharacter>() || !Player->GetHUD<ACubeHUD>() || !Cubes)
	{
		UE_LOG(LogTemp, Fatal, TEXT("CubeSmoke expected a character, HUD and rotating cube"));
		return;
	}
	const ACubeActor *Cube = *Cubes;
	const auto *Mesh = Cube->CubeMesh.Get();
	FVector Eye;
	FRotator View;
	Player->GetPlayerViewPoint(Eye, View);
	FHitResult Hit;
	FCollisionQueryParams Query;
	Query.AddIgnoredActor(Player->GetPawn());
	if (!Mesh->GetStaticMesh() || !Mesh->IsVisible() ||
	    !World.LineTraceSingleByChannel(Hit, Eye, Eye + View.Vector() * 5000, ECC_Visibility, Query) ||
	    Hit.GetActor() != Cube)
	{
		UE_LOG(LogTemp, Error, TEXT("CubeSmoke failed. Eye %s view %s cube %s mesh %s visible %d hit %s"),
		       *Eye.ToString(), *View.ToString(), *Cube->GetActorLocation().ToString(),
		       *GetNameSafe(Mesh->GetStaticMesh().Get()), Mesh->IsVisible(), *GetNameSafe(Hit.GetActor()));
		FPlatformMisc::RequestExit(false);
		return;
	}
	const FVector Spawn = Player->GetPawn()->GetActorLocation();
	const FQuat Initial = Cube->GetActorQuat();
	Player->InputKey(FInputKeyEventArgs::CreateSimulated(EKeys::W, IE_Pressed, 1.0f));
	FTimerHandle Move;
	World.GetTimerManager().SetTimer(
	    Move,
	    FTimerDelegate::CreateWeakLambda(
	        Player,
	        [Player, Spawn, Initial, Filename, WeakCube = TWeakObjectPtr<const ACubeActor>(Cube)]() {
		        Player->InputKey(FInputKeyEventArgs::CreateSimulated(EKeys::W, IE_Released, 0.0f));
		        if (!WeakCube.IsValid() || WeakCube->GetActorQuat().Equals(Initial) || !Player->GetPawn() ||
				    FVector::Dist2D(Player->GetPawn()->GetActorLocation(), Spawn) < 1.0)
		        {
			        UE_LOG(LogTemp, Fatal, TEXT("CubeSmoke expected cube rotation and W movement"));
			        return;
		        }
		        FScreenshotRequest::OnScreenshotRequestProcessed().AddWeakLambda(Player, []() {
			        UE_LOG(LogTemp, Display, TEXT("CUBE_SMOKE_PASSED"));
			        FPlatformMisc::RequestExit(false);
		        });
		        FScreenshotRequest::RequestScreenshot(Filename, false, false);
	        }),
	    0.25f, false);
}
} // namespace

void StartCubeSmoke(UWorld &World)
{
	FTimerHandle Warmup;
	World.GetTimerManager().SetTimer(
	    Warmup, FTimerDelegate::CreateWeakLambda(&World, [&World]() { RunCubeProbe(World); }), 2.0f, false);
}
#endif
