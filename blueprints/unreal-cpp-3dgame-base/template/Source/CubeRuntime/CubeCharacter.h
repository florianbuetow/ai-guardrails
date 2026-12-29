#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "CubeCharacter.generated.h"

class UInputMappingContext;
struct FInputActionValue;

UCLASS()
class CUBERUNTIME_API ACubeCharacter : public ACharacter
{
	GENERATED_BODY()

  public:
	ACubeCharacter();
	virtual void SetupPlayerInputComponent(UInputComponent *Input) override;
	virtual void EndPlay(const EEndPlayReason::Type Reason) override;

  private:
	UPROPERTY(Transient)
	TObjectPtr<UInputMappingContext> Controls;

	void MoveForward(const FInputActionValue &Value);
	void Strafe(const FInputActionValue &Value);
	void Look(const FInputActionValue &Value);
	void TogglePause();
	void RestartMap();
};
