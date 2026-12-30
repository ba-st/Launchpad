"
A LaunchpadClapCommandTest is a test class for testing the behavior of LaunchpadClapCommand
"
Class {
	#name : 'LaunchpadClapCommandTest',
	#superclass : 'LaunchpadTest',
	#category : 'Launchpad-Commands-Clap-Tests',
	#package : 'Launchpad-Commands-Clap-Tests'
}

{ #category : 'private' }
LaunchpadClapCommandTest >> contextExecuting: arguments [

  | context |
  context := self contextFor: arguments.
  self runMemoryLoggerDuring: [ context execute ].
  ^ context
]

{ #category : 'private' }
LaunchpadClapCommandTest >> contextFor: arguments [
  "Don't look for the command using its pragma, it is not available when measuring the coverage"

  ^ ( ClapContext withAll: { LaunchpadClapCommand commandSpecification } )
      arguments: arguments;
      yourself
]

{ #category : 'tests' }
LaunchpadClapCommandTest >> testDoNotExitWhenTheApplicationIsStillRunning [

  | context |
  context := ( self contextFor: #( 'launchpad' 'start' 'broken' '-wait' ) )
               beObeyingExits;
               yourself.
  self runMemoryLoggerDuring: [ context execute ].
  runningApplication := LaunchpadApplication currentlyRunning.

  self deny: context shouldObeyExit
]

{ #category : 'tests' }
LaunchpadClapCommandTest >> testHelpIsHandledByLaunchpad [

  self assert: ( self contextExecuting: #( 'launchpad' '--help' ) ) exitException isSuccess
]

{ #category : 'tests' }
LaunchpadClapCommandTest >> testMissingArguments [

  self deny: ( self contextExecuting: #( 'launchpad' ) ) exitException isSuccess
]

{ #category : 'tests' }
LaunchpadClapCommandTest >> testOptionsArePassedToLaunchpad [

  self assert:
    ( self contextExecuting: #( 'launchpad' 'start' '--dry-run' 'greeter' '--name=John' ) )
      exitException isSuccess.

  self deny:
    ( self contextExecuting: #( 'launchpad' 'start' '--dry-run' 'greeter' ) ) exitException
      isSuccess
]
