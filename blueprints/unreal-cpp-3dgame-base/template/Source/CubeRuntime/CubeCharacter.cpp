#include "CubeCharacter.h"
#include "Camera/CameraComponent.h"
#include "EnhancedInputComponent.h"
#include "EnhancedInputSubsystems.h"
#include "Engine/LocalPlayer.h"
#include "GameFramework/PlayerController.h"
#include "InputAction.h"
#include "InputMappingContext.h"
#include "InputModifiers.h"
#include "Kismet/GameplayStatics.h"
#include "Misc/App.h"

ACubeCharacter::ACubeCharacter()
{
	UCameraComponent *Camera = CreateDefaultSubobject<UCameraComponent>(TEXT("Camera"));
	Camera->SetupAttachment(GetRootComponent());
	Camera->SetRelativeLocation(FVector(0, 0, 64));
	Camera->bUsePawnControlRotation = true;
}

void ACubeCharacter::SetupPlayerInputComponent(UInputComponent *Input)
{
	Super::SetupPlayerInputComponent(Input);
	auto *Bindings = CastChecked<UEnhancedInputComponent>(Input);
	auto *Player = CastChecked<APlayerController>(GetController());
	auto *Subsystem =
	    ULocalPlayer::GetSubsystem<UEnhancedInputLocalPlayerSubsystem>(Player->GetLocalPlayer());
	if (!Subsystem)
	{
		UE_LOG(LogTemp, Fatal, TEXT("CubeRuntime needs the Enhanced Input local player subsystem"));
		return;
	}
	if (Controls)
	{
		Subsystem->RemoveMappingContext(Controls);
	}
	Controls = NewObject<UInputMappingContext>(this);

	auto Map = [this](const FKey &Key, EInputActionValueType Type) {
		auto *Action = NewObject<UInputAction>(Controls);
		Action->ValueType = Type;
		Controls->MapKey(Action, Key);
		return Action;
	};
	auto MapAxis = [this, &Map](const FKey &Positive, const FKey &Negative) {
		auto *Action = Map(Positive, EInputActionValueType::Axis1D);
		Action->AccumulationBehavior = EInputActionAccumulationBehavior::Cumulative;
		Controls->MapKey(Action, Negative).Modifiers.Add(NewObject<UInputModifierNegate>(Controls));
		return Action;
	};

	Bindings->BindAction(MapAxis(EKeys::W, EKeys::S), ETriggerEvent::Triggered, this,
	                     &ACubeCharacter::MoveForward);
	Bindings->BindAction(MapAxis(EKeys::D, EKeys::A), ETriggerEvent::Triggered, this,
	                     &ACubeCharacter::Strafe);
	Bindings->BindAction(Map(EKeys::Mouse2D, EInputActionValueType::Axis2D), ETriggerEvent::Triggered, this,
	                     &ACubeCharacter::Look);
	auto *JumpAction = Map(EKeys::SpaceBar, EInputActionValueType::Boolean);
	Bindings->BindAction(JumpAction, ETriggerEvent::Started, this, &ACharacter::Jump);
	Bindings->BindAction(JumpAction, ETriggerEvent::Completed, this, &ACharacter::StopJumping);
	auto *PauseAction = Map(EKeys::P, EInputActionValueType::Boolean);
	PauseAction->bTriggerWhenPaused = true;
	Bindings->BindAction(PauseAction, ETriggerEvent::Started, this, &ACubeCharacter::TogglePause);
	auto *ResetAction = Map(EKeys::R, EInputActionValueType::Boolean);
	ResetAction->bTriggerWhenPaused = true;
	Bindings->BindAction(ResetAction, ETriggerEvent::Started, this, &ACubeCharacter::RestartMap);
	Subsystem->AddMappingContext(Controls, 0);
}

void ACubeCharacter::EndPlay(const EEndPlayReason::Type Reason)
{
	if (auto *Player = Cast<APlayerController>(GetController()))
	{
		if (auto *Subsystem =
		        ULocalPlayer::GetSubsystem<UEnhancedInputLocalPlayerSubsystem>(Player->GetLocalPlayer()))
		{
			Subsystem->RemoveMappingContext(Controls);
		}
	}
	Super::EndPlay(Reason);
}

void ACubeCharacter::MoveForward(const FInputActionValue &Value)
{
	AddMovementInput(GetActorForwardVector(), Value.Get<float>());
}

void ACubeCharacter::Strafe(const FInputActionValue &Value)
{
	AddMovementInput(GetActorRightVector(), Value.Get<float>());
}

void ACubeCharacter::Look(const FInputActionValue &Value)
{
	// Ignore cursor recentering at window creation and physical input during unattended tests.
	if (FApp::IsUnattended() || GetGameTimeSinceCreation() < 0.25f)
	{
		return;
	}
	const FVector2D Delta = Value.Get<FVector2D>();
	AddControllerYawInput(Delta.X);
	AddControllerPitchInput(-Delta.Y);
}

void ACubeCharacter::TogglePause()
{
	if (!UGameplayStatics::SetGamePaused(this, !UGameplayStatics::IsGamePaused(this)))
	{
		UE_LOG(LogTemp, Error, TEXT("Failed to change pause state"));
	}
}

void ACubeCharacter::RestartMap()
{
	UGameplayStatics::OpenLevel(this, FName(*UGameplayStatics::GetCurrentLevelName(this)));
}
