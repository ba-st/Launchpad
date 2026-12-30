"
I make the launchpad command available on the command line of Pharo 14, where commands are Clap applications.
"
Class {
	#name : 'LaunchpadClapCommand',
	#superclass : 'ClapApplication',
	#category : 'Launchpad-Commands-Clap',
	#package : 'Launchpad-Commands-Clap'
}

{ #category : 'command line' }
LaunchpadClapCommand class >> commandSpecification [

  <commandline>
  ^ ( ClapCommandSpec id: LaunchpadCommandLineHandler commandName )
      description: LaunchpadCommandLineHandler description;
      commandClass: self;
      add: ( LaunchpadClapCommandArguments id: #arguments );
      yourself
]

{ #category : 'private' }
LaunchpadClapCommand >> arguments [

  ^ self positional: #arguments ifAbsent: [ #(  ) ]
]

{ #category : 'evaluating' }
LaunchpadClapCommand >> execute [
  "Clap exits when a command finishes, but the started application can still be running"

  LaunchpadCommandLineHandler activateWith: ( CommandLineArguments withArguments: self arguments ).
  self context doNotObeyExits
]
