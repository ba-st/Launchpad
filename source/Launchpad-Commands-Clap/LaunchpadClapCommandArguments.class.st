"
I match all the words following the launchpad command, options included, so Launchpad can parse them by itself.
"
Class {
	#name : 'LaunchpadClapCommandArguments',
	#superclass : 'ClapPositional',
	#category : 'Launchpad-Commands-Clap',
	#package : 'Launchpad-Commands-Clap'
}

{ #category : 'matching' }
LaunchpadClapCommandArguments >> canMatchWith: word [

  ^ true
]

{ #category : 'initialization' }
LaunchpadClapCommandArguments >> initialize [

  super initialize.
  self multiple: true
]
