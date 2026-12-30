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
  context := ClapContext withPragmaCommands
               arguments: arguments;
               yourself.
  self runMemoryLoggerDuring: [ context execute ].
  ^ context
]

{ #category : 'tests' }
LaunchpadClapCommandTest >> testDoNotExitWhenTheApplicationIsStillRunning [

  | context |
  context := ClapContext withPragmaCommands
               beObeyingExits;
               arguments: #( 'launchpad' 'start' 'broken' '-wait' );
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
