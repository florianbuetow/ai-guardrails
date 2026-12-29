#include "../CubeActor.h"

#if WITH_DEV_AUTOMATION_TESTS
#include "Components/StaticMeshComponent.h"
#include "../CubeCharacter.h"
#include "../CubeGameMode.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "EngineUtils.h"
#include "GameFramework/PlayerController.h"
#include "Misc/AutomationTest.h"

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FCubeRotationTest, "CubeRuntime.Rotation",
                                 EAutomationTestFlags::ClientContext | EAutomationTestFlags::ProductFilter)

bool FCubeRotationTest::RunTest(const FString &)
{
	const FQuat Step = ACubeActor::StepRotation(90, 0.5);
	TestTrue(TEXT("Half a second at 90 degrees/s gives 45 degrees"),
	         FMath::IsNearlyEqual(Step.GetAngle(), UE_DOUBLE_PI / 4));
	TestTrue(TEXT("Two half steps equal one full step"),
	         (Step * Step).Equals(ACubeActor::StepRotation(90, 1)));
	TestTrue(TEXT("Zero elapsed time preserves orientation"), ACubeActor::StepRotation(90, 0).IsIdentity());
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FCubeSpawnTest, "CubeRuntime.Spawn",
                                 EAutomationTestFlags::ClientContext | EAutomationTestFlags::ProductFilter)

bool FCubeSpawnTest::RunTest(const FString &)
{
	for (const FWorldContext &Context : GEngine->GetWorldContexts())
	{
		UWorld *World = Context.World();
		if (!World || !World->IsGameWorld())
		{
			continue;
		}
		APlayerController *Player = World->GetFirstPlayerController();
		if (!TestNotNull(TEXT("Local player"), Player))
		{
			return false;
		}
		TestNotNull(TEXT("FPS character"), Player->GetPawn<ACubeCharacter>());
		TestNotNull(TEXT("Cube HUD"), Player->GetHUD<ACubeHUD>());
		int32 Count = 0;
		for (TActorIterator<ACubeActor> Cube(World); Cube; ++Cube)
		{
			++Count;
			TestNotNull(TEXT("Assigned mesh"), Cube->CubeMesh->GetStaticMesh().Get());
			TestTrue(TEXT("Rotation enabled"), Cube->IsActorTickEnabled() && Cube->DegreesPerSecond != 0.0);
			TestTrue(TEXT("Collision enabled"), Cube->CubeMesh->IsCollisionEnabled());
		}
		TestEqual(TEXT("One starter cube"), Count, 1);
		return true;
	}
	AddError(TEXT("Run CubeRuntime.Spawn in standalone game mode"));
	return false;
}
#endif
