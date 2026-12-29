Class {
	#name : #SpToploButtonBarAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #tests }
SpToploButtonBarAdapterTest >> testLastButtonIsAtTheEndOfTheWindow [

	#( 1 3 ) do: [ :numberOfButtons |
		| presenter bar |
		presenter := SpPresenter newApplication: application.
		bar := presenter newButtonBar.
		numberOfButtons timesRepeat: [ bar add: presenter newButton ].
		presenter layout: (SpBoxLayout newTopToBottom
			 add: bar expand: false;
			 yourself).
		presenter asWindow
			initialExtent: 400 @ 100;
			open.
		self waitUntilUIRedrawed.
		self assert: bar items last adapter widget boundsInSpace asRectangle right equals: 395 ]
]
