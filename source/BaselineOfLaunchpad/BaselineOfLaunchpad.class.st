Class {
	#name : 'BaselineOfLaunchpad',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfLaunchpad',
	#package : 'BaselineOfLaunchpad'
}

{ #category : 'post-load actions' }
BaselineOfLaunchpad >> addLaunchpadLogRecordAsGlobalAndConfigureTransientClasses [
  "Look up the classes by name: this method is compiled before the packages defining them are loaded"

  Smalltalk at: #LaunchpadLogRecord put: ( self classNamed: #LogRecord ).
  self configureAsTransientInstancesOfAll:
    ( #( ApplicationConfiguration CurrentlyRunningLaunchpadApplication
         LaunchpadApplication ) collect: [ :className | self classNamed: className ] )
]

{ #category : 'baselines' }
BaselineOfLaunchpad >> baseline: spec [

  <baseline>
  spec for: #pharo do: [
      spec
        preLoadDoIt: #closeWelcomeWindow;
        postLoadDoIt: #addLaunchpadLogRecordAsGlobalAndConfigureTransientClasses.
      self
        setUpDependencies: spec;
        setUpPackages: spec.

      spec
        group: 'Development' with: #( 'Tests' 'Tools' );
        group: 'CI' with: 'Tests';
        group: 'default' with: 'Development'
    ].

  spec for: #'pharo14.x' do: [ self setUpClapPackages: spec ]
]

{ #category : 'post-load actions' }
BaselineOfLaunchpad >> closeWelcomeWindow [
	"Workaround for https://github.com/pharo-project/pharo/issues/13788"

	Smalltalk globals
		at: #StWelcomeBrowser
		ifPresent: [ :class |
		class allInstancesDo: [ :browser | browser owner close ] ].
	Smalltalk garbageCollect
]

{ #category : 'post-load actions' }
BaselineOfLaunchpad >> configureAsTransientInstancesOfAll: aClassCollection [

	aClassCollection do: #makeInstancesDbTransient
]

{ #category : 'accessing' }
BaselineOfLaunchpad >> projectClass [

	^ MetacelloCypressBaselineProject
]

{ #category : 'baselines' }
BaselineOfLaunchpad >> setUpClapPackages: spec [
  "Since Pharo 14 the commands available on the command line must be Clap applications"

  spec
    package: 'Launchpad-Commands-Clap' with: [ spec requires: 'Launchpad-Commands' ];
    group: 'Deployment' with: 'Launchpad-Commands-Clap'.

  spec
    package: 'Launchpad-Commands-Clap-Tests'
    with: [ spec requires: #( 'Launchpad-Commands-Clap' 'Launchpad-Commands-Tests' ) ];
    group: 'Tests' with: 'Launchpad-Commands-Clap-Tests'
]

{ #category : 'baselines' }
BaselineOfLaunchpad >> setUpDependencies: spec [

  spec
    baseline: 'Buoy' with: [ spec repository: 'github://ba-st/Buoy:v9' ];
    project: 'Buoy-Deployment' copyFrom: 'Buoy' with: [ spec loads: 'Deployment' ];
    project: 'Buoy-SUnit' copyFrom: 'Buoy' with: [ spec loads: 'Dependent-SUnit-Extensions' ];
    project: 'Buoy-Tools' copyFrom: 'Buoy' with: [ spec loads: 'Tools' ].

  spec
    baseline: 'Bell' with: [ spec repository: 'github://ba-st/Bell:v5' ];
    project: 'Bell-Deployment' copyFrom: 'Bell' with: [ spec loads: 'Deployment' ];
    project: 'Bell-SUnit' copyFrom: 'Bell' with: [ spec loads: 'Dependent-SUnit-Extensions' ].

  spec
    baseline: 'INIParser' with: [ spec repository: 'github://ba-st-dependencies/INI-Parser:v4' ];
    project: 'INIParser-Deployment' copyFrom: 'INIParser' with: [ spec loads: 'Deployment' ].

  spec
    baseline: 'Hyperspace' with: [ spec repository: 'github://ba-st/Hyperspace:v9' ];
    project: 'Hyperspace-SUnit'
    copyFrom: 'Hyperspace'
    with: [ spec loads: 'Dependent-SUnit-Extensions' ]
]

{ #category : 'baselines' }
BaselineOfLaunchpad >> setUpDeploymentPackages: spec [

  spec
    package: 'Launchpad-Configuration-Pharo-Extensions';
    group: 'Deployment' with: 'Launchpad-Configuration-Pharo-Extensions'.

  spec
    package: 'Launchpad-Configuration' with: [
        spec requires:
            #( 'Bell-Deployment' 'INIParser-Deployment' 'Buoy-Deployment' 'Launchpad-Configuration-Pharo-Extensions' )
      ];
    group: 'Deployment' with: 'Launchpad-Configuration'.

  spec
    package: 'Launchpad-Applications' with: [ spec requires: 'Bell-Deployment' ];
    group: 'Deployment' with: 'Launchpad-Applications'.

  spec
    package: 'Launchpad-Commands'
    with: [ spec requires: #( 'Launchpad-Applications' 'Launchpad-Configuration' ) ];
    group: 'Deployment' with: 'Launchpad-Commands'.

  spec
    package: 'Launchpad-Commands-Pharo' with: [ spec requires: 'Launchpad-Commands' ];
    group: 'Deployment' with: 'Launchpad-Commands-Pharo'.

  spec
    package: 'Launchpad-Tracing-Pharo' with: [ spec requires: 'Launchpad-Applications' ];
    group: 'Deployment' with: 'Launchpad-Tracing-Pharo'.

  spec
    package: 'Launchpad-Tracing' with: [ spec requires: 'Launchpad-Tracing-Pharo' ];
    group: 'Deployment' with: 'Launchpad-Tracing'.

  spec
    package: 'Launchpad-Tracing-Fuel' with: [ spec requires: 'Launchpad-Tracing' ];
    group: 'Deployment' with: 'Launchpad-Tracing-Fuel'
]

{ #category : 'baselines' }
BaselineOfLaunchpad >> setUpExamplePackages: spec [

	spec
		package: 'Launchpad-Examples' with: [ spec requires: 'Deployment' ];
		group: 'Examples' with: #( 'Deployment' 'Launchpad-Examples' )
]

{ #category : 'baselines' }
BaselineOfLaunchpad >> setUpPackages: spec [

  self
    setUpDeploymentPackages: spec;
    setUpExamplePackages: spec;
    setUpSUnitPackages: spec;
    setUpTestPackages: spec.

  spec
    package: 'Launchpad-Development-Tools'
    with: [ spec requires: #( 'Launchpad-Applications' 'Launchpad-Configuration' ) ];
    group: 'Tools' with: #( 'Buoy-Tools' 'Launchpad-Development-Tools' )
]

{ #category : 'baselines' }
BaselineOfLaunchpad >> setUpSUnitPackages: spec [

	spec
		package: 'Launchpad-SUnit' with: [ 
			spec requires:
					#( 'Buoy-SUnit' 'Bell-SUnit' 'Launchpad-Applications' 'Launchpad-Commands' ) ];
		group: 'Dependent-SUnit-Extensions' with: 'Launchpad-SUnit'
]

{ #category : 'baselines' }
BaselineOfLaunchpad >> setUpTestPackages: spec [

  spec
    package: 'Launchpad-Configuration-Tests'
    with: [ spec requires: #( 'Launchpad-Configuration' 'Launchpad-SUnit' ) ];
    group: 'Tests' with: 'Launchpad-Configuration-Tests'.

  spec
    package: 'Launchpad-Applications-Tests'
    with: [ spec requires: #( 'Launchpad-Applications' 'Launchpad-SUnit' ) ];
    group: 'Tests' with: 'Launchpad-Applications-Tests'.

  spec
    package: 'Launchpad-Tracing-Tests' with: [ spec requires: 'Launchpad-Tracing' ];
    group: 'Tests' with: 'Launchpad-Tracing-Tests'.

  spec
    package: 'Launchpad-Tracing-Pharo-Tests'
    with: [ spec requires: #( 'Launchpad-Tracing' 'Launchpad-Tracing-Fuel' ) ];
    group: 'Tests' with: 'Launchpad-Tracing-Pharo-Tests'.

  spec
    package: 'Launchpad-Commands-Tests'
    with: [
        spec requires: #( 'Examples' 'Launchpad-Commands' 'Launchpad-SUnit' 'Hyperspace-SUnit' ) ];
    group: 'Tests' with: 'Launchpad-Commands-Tests'.

  spec
    package: 'Launchpad-Commands-Pharo-Tests'
    with: [ spec requires: #( 'Launchpad-Commands-Tests' 'Launchpad-Commands-Pharo' ) ];
    group: 'Tests' with: 'Launchpad-Commands-Pharo-Tests'
]
