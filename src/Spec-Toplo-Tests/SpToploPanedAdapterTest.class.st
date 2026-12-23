Class {
	#name : #SpToploPanedAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #tests }
SpToploPanedAdapterTest >> testBoxLayoutBorderWidth [

	| presenter layout widget |
	presenter := SpPresenter newApplication: application.
	layout := SpBoxLayout newVertical
		borderWidth: 15;
		add: (presenter newLabel label: 'Test');
		yourself.
	presenter layout: layout.
	presenter build.
	widget := presenter adapter widget.
	self assert: widget padding equals: (BlInsets all: 15)
]

{ #category : #tests }
SpToploPanedAdapterTest >> testBoxLayoutSpacing [

	| presenter layout startPane |
	presenter := SpPresenter newApplication: application.
	layout := SpBoxLayout newVertical
		spacing: 20;
		add: (presenter newLabel label: 'First');
		add: (presenter newLabel label: 'Second');
		yourself.
	presenter layout: layout.
	presenter build.
	startPane := presenter adapter instVarNamed: #startPane.
	self assert: startPane layout interspace equals: 20
]

{ #category : #tests }
SpToploPanedAdapterTest >> testHorizontalPanedContainsBothChildrenAndDivider [

	| presenter left right widget |
	presenter := SpPresenter newApplication: application.
	left := presenter newLabel label: 'Left'.
	right := presenter newLabel label: 'Right'.
	presenter layout: (SpPanedLayout newHorizontal
			 add: left;
			 add: right;
			 yourself).
	presenter build.
	widget := presenter adapter widget.
	self assert: widget isHorizontal.
	self assert: widget dividers size equals: 1.
	self assert: (widget children includes: left adapter widget).
	self assert: (widget children includes: right adapter widget)
]

{ #category : #tests }
SpToploPanedAdapterTest >> testPositionOfSliderInPixels [

	| presenter left right |
	presenter := SpPresenter newApplication: application.
	left := presenter newLabel.
	right := presenter newLabel.
	presenter layout: (SpPanedLayout newLeftToRight
		 positionOfSlider: 120;
		 add: left;
		 add: right;
		 yourself).
	presenter open resize: 600 @ 400.
	self waitUntilUIRedrawed.
	self assert: (left adapter widget width closeTo: 120 precision: 1)
]

{ #category : #tests }
SpToploPanedAdapterTest >> testPositionOfSliderIsAShareOfThePane [

	| presenter left right |
	presenter := SpPresenter newApplication: application.
	left := presenter newLabel.
	right := presenter newLabel.
	presenter layout: (SpPanedLayout newLeftToRight
		 positionOfSlider: 30 percent;
		 add: left;
		 add: right;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed.
	self assert: (left adapter widget width closeTo: presenter adapter widget width * 0.3 precision: 1).
	self assert: (right adapter widget width closeTo: presenter adapter widget width * 0.7 precision: 1)
]

{ #category : #tests }
SpToploPanedAdapterTest >> testPositionOfSliderOfAVerticalLayout [

	| presenter top bottom |
	presenter := SpPresenter newApplication: application.
	top := presenter newLabel.
	bottom := presenter newLabel.
	presenter layout: (SpPanedLayout newTopToBottom
		 positionOfSlider: 0.8;
		 add: top;
		 add: bottom;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed.
	self assert: (top adapter widget height closeTo: presenter adapter widget height * 0.8 precision: 1)
]

{ #category : #tests }
SpToploPanedAdapterTest >> testReplaceFirstKeepsTheBorderWidthOfTheReplacement [

	| presenter left replacement |
	presenter := SpPresenter newApplication: application.
	left := presenter newPresenter
		        layout: (SpBoxLayout newTopToBottom
			         borderWidth: 3;
			         yourself);
		        yourself.
	replacement := presenter newPresenter
		               layout: (SpBoxLayout newTopToBottom
			                borderWidth: 30;
			                yourself);
		               yourself.
	presenter layout: (SpPanedLayout newLeftToRight
		 add: left;
		 add: presenter newLabel;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed.
	presenter adapter widgetSpace deferAndSettle: [ presenter layout replaceFirst: replacement ].
	self assert: replacement adapter widget padding equals: (BlInsets all: 30)
]

{ #category : #tests }
SpToploPanedAdapterTest >> testReplaceFirstKeepsThePlaceAndTheSize [

	| presenter left right replacement |
	presenter := SpPresenter newApplication: application.
	left := presenter newLabel.
	right := presenter newLabel.
	replacement := presenter newLabel.
	presenter layout: (SpPanedLayout newLeftToRight
		 positionOfSlider: 30 percent;
		 add: left;
		 add: right;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed.
	presenter adapter widgetSpace deferAndSettle: [ presenter layout replaceFirst: replacement ].
	self assert: presenter adapter children asArray equals: {
		replacement adapter widget.
		right adapter widget }.
	self assert: presenter adapter widget dividers size equals: 1.
	self assert: (replacement adapter widget width closeTo: presenter adapter widget width * 0.3 precision: 1).
	self assert: right adapter widget position x >= replacement adapter widget width
]

{ #category : #tests }
SpToploPanedAdapterTest >> testReplaceSecondKeepsTheSizeChosenByTheUser [

	| presenter left right replacement divider |
	presenter := SpPresenter newApplication: application.
	left := presenter newLabel.
	right := presenter newLabel.
	replacement := presenter newLabel.
	presenter layout: (SpPanedLayout newLeftToRight
		 add: left;
		 add: right;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed.
	divider := presenter adapter widget dividers first.
	divider eventSimulator dragBy: 60 @ 0.
	self waitUntilUIRedrawed.
	self assert: left adapter widget width > right adapter widget width.
	presenter adapter widgetSpace deferAndSettle: [ presenter layout replaceSecond: replacement ].
	self assert: presenter adapter children asArray equals: {
		left adapter widget.
		replacement adapter widget }.
	self assert: (replacement adapter widget width closeTo: presenter adapter widget width - left adapter widget width precision: 1).
	self assert: left adapter widget width > replacement adapter widget width
]

{ #category : #tests }
SpToploPanedAdapterTest >> testVerticalPanedContainsBothChildrenAndDivider [

	| presenter top bottom widget |
	presenter := SpPresenter newApplication: application.
	top := presenter newLabel label: 'Top'.
	bottom := presenter newLabel label: 'Bottom'.
	presenter layout: (SpPanedLayout newVertical
			 add: top;
			 add: bottom;
			 yourself).
	presenter build.
	widget := presenter adapter widget.
	self assert: widget isVertical.
	self assert: widget dividers size equals: 1.
	self assert: (widget children includes: top adapter widget).
	self assert: (widget children includes: bottom adapter widget)
]
