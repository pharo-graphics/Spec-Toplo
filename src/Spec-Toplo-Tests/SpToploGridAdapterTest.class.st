Class {
	#name : #SpToploGridAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #private }
SpToploGridAdapterTest >> assertRowBelow: aLayout isUnder: aButton in: aPresenter [

	| below window |
	below := aPresenter newButton label: 'Below'.
	aPresenter layout: (SpGridLayout new
		 beColumnNotHomogeneous;
		 beRowNotHomogeneous;
		 add: aLayout atPoint: 1 @ 1;
		 add: below atPoint: 1 @ 2;
		 yourself).
	window := aPresenter asWindow.
	window open.
	window adapter widget settle.

	self assert: below adapter widget positionInSpace y >= (aButton adapter widget positionInSpace y + aButton adapter widget height)
]

{ #category : #tests }
SpToploGridAdapterTest >> testAlignedLabelFollowsItsText [

	| presenter label window width |
	presenter := application instantiate: SpPresenter.
	label := presenter newLabel label: 'Short'.
	presenter layout: (SpGridLayout new
		 beColumnHomogeneous;
		 beRowHomogeneous;
		 column: 1 withConstraints: [ :constraints |
			 constraints
				 vAlignCenter;
				 hAlignCenter ];
		 add: label atPoint: 1 @ 1;
		 yourself).
	window := presenter asWindow.
	window open.
	window adapter widget settle.
	width := label adapter widget width.

	label label: 'A much longer text'.
	window adapter widget settle.

	self assert: label adapter widget width > width
]

{ #category : #tests }
SpToploGridAdapterTest >> testAlignmentOfAColumnWhoseRowIsExpanded [

	| presenter button window |
	presenter := application instantiate: SpPresenter.
	button := presenter newButton label: 'Button'.
	presenter layout: (SpGridLayout new
		 row: 1 expand: true;
		 column: 1 withConstraints: [ :constraints | constraints vAlignEnd ];
		 borderWidth: 0;
		 add: button atPoint: 1 @ 1;
		 yourself).
	window := presenter asWindow.
	window open.
	window adapter widget settle.

	self assert: button adapter widget bounds top > 0.
	self assert: button adapter widget bounds bottom equals: presenter adapter widget height
]

{ #category : #tests }
SpToploGridAdapterTest >> testAlignmentOfARowWhoseColumnIsExpanded [

	| presenter button window |
	presenter := application instantiate: SpPresenter.
	button := presenter newButton label: 'Button'.
	presenter layout: (SpGridLayout new
		 column: 1 expand: true;
		 row: 1 withConstraints: [ :constraints | constraints hAlignEnd ];
		 borderWidth: 0;
		 add: button atPoint: 1 @ 1;
		 yourself).
	window := presenter asWindow.
	window open.
	window adapter widget settle.

	self assert: button adapter widget bounds left > 0.
	self assert: button adapter widget bounds right equals: presenter adapter widget width
]

{ #category : #tests }
SpToploGridAdapterTest >> testBorderWidth [

	| presenter gridLayout window |
	presenter := application instantiate: SpPresenter.
	gridLayout :=
		SpGridLayout new
			borderWidth: 15;
			add: (presenter newLabel label: 'Test') atPoint: 1 @ 1;
			yourself.

	presenter layout: gridLayout.
	window := presenter asWindow.
	window open.
	window adapter widget settle.

	self assert: presenter adapter widget padding equals: (BlInsets all: 15)
]

{ #category : #tests }
SpToploGridAdapterTest >> testCellAlignment [

	| presenter button window bounds |
	presenter := application instantiate: SpPresenter.
	button := presenter newButton label: 'Aligned'.
	presenter layout: (SpGridLayout new
		 beColumnHomogeneous;
		 beRowHomogeneous;
		 add: button atPoint: 1 @ 1;
		 yourself).
	(presenter layout constraintsFor: button)
		vAlignCenter;
		hAlignCenter.
	window := presenter asWindow.
	window open.
	window adapter widget settle.

	bounds := button adapter widget bounds.
	self assert: bounds width > 0.
	self assert: bounds height > 0.
	self assert: bounds left > presenter layout borderWidth.
	self assert: bounds top > presenter layout borderWidth.
	self assert: bounds left equals: presenter adapter widget width - bounds right.
	self assert: bounds top equals: presenter adapter widget height - bounds bottom
]

{ #category : #tests }
SpToploGridAdapterTest >> testChildrenAreInTheirCells [
	"Whatever the order in which they are added, and with an empty cell"

	| presenter topRight bottomRight topLeft window |
	presenter := application instantiate: SpPresenter.
	topRight := presenter newButton label: 'Top right'.
	bottomRight := presenter newButton label: 'Bottom right'.
	topLeft := presenter newButton label: 'Top left'.

	presenter layout: (SpGridLayout new
		 add: topRight atPoint: 2 @ 1;
		 add: bottomRight atPoint: 2 @ 2;
		 add: topLeft atPoint: 1 @ 1;
		 yourself).
	window := presenter asWindow.
	window open.
	window adapter widget settle.

	self assert: topLeft adapter widget bounds right < topRight adapter widget bounds left.
	self assert: topLeft adapter widget bounds top equals: topRight adapter widget bounds top.
	self assert: bottomRight adapter widget bounds left equals: topRight adapter widget bounds left.
	self assert: bottomRight adapter widget bounds top > topRight adapter widget bounds bottom
]

{ #category : #tests }
SpToploGridAdapterTest >> testColumnAndRowSpacing [

	| presenter label1 label2 label3 label4 window |
	presenter := application instantiate: SpPresenter.
	label1 := presenter newLabel label: '1'.
	label2 := presenter newLabel label: '2'.
	label3 := presenter newLabel label: '3'.
	label4 := presenter newLabel label: '4'.

	presenter layout: (SpGridLayout new
		 columnSpacing: 12;
		 rowSpacing: 7;
		 add: label1 atPoint: 1 @ 1;
		 add: label2 atPoint: 2 @ 1;
		 add: label3 atPoint: 1 @ 2;
		 add: label4 atPoint: 2 @ 2;
		 yourself).
	window := presenter asWindow.
	window open.
	window adapter widget settle.

	self assert: label2 adapter widget bounds left - label1 adapter widget bounds right equals: 12.
	self assert: label4 adapter widget bounds left - label3 adapter widget bounds right equals: 12.
	self assert: label3 adapter widget bounds top - label1 adapter widget bounds bottom equals: 7.
	self assert: label4 adapter widget bounds top - label2 adapter widget bounds bottom equals: 7
]

{ #category : #tests }
SpToploGridAdapterTest >> testGridDoesNotCutTheCornersOfItsWidgets [

	| presenter |
	presenter := SpPresenter newApplication: application.
	presenter layout: (SpGridLayout new
		 add: (presenter newLabel
			  label: 'Label';
			  yourself)
		 atPoint: 1 @ 1;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed.
	self assert: (presenter adapter widget containsPoint: 0.5 @ 0.5)
]

{ #category : #tests }
SpToploGridAdapterTest >> testHiddenWidgetDoesNotExpandItsColumn [

	| presenter hidden last window |
	presenter := application instantiate: SpPresenter.
	hidden := presenter newButton label: 'Hidden'.
	last := presenter newButton label: 'Last'.
	presenter layout: (SpGridLayout new
		 beColumnNotHomogeneous;
		 borderWidth: 0;
		 columnSpacing: 10;
		 add: hidden atPoint: 1 @ 1;
		 add: last atPoint: 2 @ 1;
		 yourself).
	hidden hide.
	window := presenter asWindow.
	window open.
	window adapter widget settle.

	self assert: last adapter widget bounds left equals: 10
]

{ #category : #tests }
SpToploGridAdapterTest >> testHomogeneousRowsOfAGridThatFitsItsContent [

	| presenter grid label button window |
	presenter := application instantiate: SpPresenter.
	grid := presenter instantiate: SpPresenter.
	label := grid newLabel label: 'Label'.
	button := grid newButton label: 'Button'.
	grid layout: (SpGridLayout new
		 beRowHomogeneous;
		 add: label atPoint: 1 @ 1;
		 add: button atPoint: 1 @ 2;
		 yourself).
	presenter layout: (SpBoxLayout newTopToBottom
		 add: grid expand: false;
		 yourself).
	window := presenter asWindow.
	window open.
	window adapter widget settle.

	self assert: button adapter widget height > 0.
	self assert: label adapter widget height equals: button adapter widget height
]

{ #category : #tests }
SpToploGridAdapterTest >> testLastCellKeepsTheSizeOfItsWidget [
	"Nothing is expanded, so the grid leaves the rest of the window empty"

	| presenter button window |
	presenter := application instantiate: SpPresenter.
	button := presenter newButton label: 'Button'.
	presenter layout: (SpGridLayout new
		 beColumnNotHomogeneous;
		 beRowNotHomogeneous;
		 add: (presenter newLabel label: 'Label') atPoint: 1 @ 1;
		 add: button atPoint: 2 @ 2;
		 yourself).
	window := presenter asWindow.
	window initialExtent: 600 @ 400.
	window open.
	window adapter widget settle.

	self assert: button adapter widget width < 200.
	self assert: button adapter widget height < 100
]

{ #category : #tests }
SpToploGridAdapterTest >> testNonHomogeneousGridWithExpandableColumn [

	| presenter label input gridLayout window |
	presenter := application instantiate: SpPresenter.
	label := presenter newLabel label: 'Repository Name:'.
	input := presenter newTextInput.

	gridLayout :=
		SpGridLayout new
			beColumnNotHomogeneous;
			column: 2 expand: true;
			add: label atPoint: 1 @ 1;
			add: input atPoint: 2 @ 1;
			yourself.

	presenter layout: gridLayout.
	window := presenter asWindow.
	window
		initialExtent: 350 @ 200;
		open.
	window adapter widget settle.

	self assert: label adapter widget width < input adapter widget width.
	self assert: input adapter widget width > 100.
	self assert: input adapter widget height >= 20
]

{ #category : #tests }
SpToploGridAdapterTest >> testRowBelowANestedBoxWithAWrappedLabel [
	"The columns of the box share its width, so the hint has less room than its text needs"

	| presenter lastButton |
	presenter := application instantiate: SpPresenter.
	lastButton := presenter newButton label: 'Last'.
	self
		assertRowBelow: (SpBoxLayout newLeftToRight
			 add: (presenter newButton label: 'Short');
			 add: (SpBoxLayout newTopToBottom
				  add: (presenter newButton label: 'A button with a long label, wider than the hint') expand: false;
				  add: (presenter newLabel
					   label: 'A hint with some words, shorter than it';
					   beWrap;
					   yourself)
				  expand: false;
				  add: lastButton expand: false;
				  yourself);
			 yourself)
		isUnder: lastButton
		in: presenter
]

{ #category : #tests }
SpToploGridAdapterTest >> testRowBelowANestedGridWithAWrappedLabel [
	"The columns of the inner grid share its width, so the hint has less room than its text needs"

	| presenter lastButton |
	presenter := application instantiate: SpPresenter.
	lastButton := presenter newButton label: 'Last'.
	self
		assertRowBelow: (SpGridLayout new
			 beColumnNotHomogeneous;
			 beRowNotHomogeneous;
			 borderWidth: 0;
			 column: 1 expand: true;
			 column: 2 expand: true;
			 add: (presenter newButton label: 'Short') atPoint: 1 @ 1;
			 add: (presenter newButton label: 'A button with a long label, wider than the hint') atPoint: 2 @ 1;
			 add: (presenter newLabel
				  label: 'A hint with some words, shorter than it';
				  beWrap;
				  yourself)
			 atPoint: 2 @ 2;
			 add: lastButton atPoint: 2 @ 3;
			 yourself)
		isUnder: lastButton
		in: presenter
]

{ #category : #tests }
SpToploGridAdapterTest >> testSpannedColumnsWithoutOtherWidgetsTakeTheRemainingWidth [

	| presenter input window |
	presenter := application instantiate: SpPresenter.
	input := presenter newTextInput.
	presenter layout: (SpGridLayout new
		 beColumnNotHomogeneous;
		 add: (presenter newLabel label: 'Name:') atPoint: 1 @ 1;
		 add: input atPoint: 2 @ 1 span: 2 @ 1;
		 yourself).
	window := presenter asWindow.
	window open.
	window adapter widget settle.

	self assert: input adapter widget bounds right equals: presenter adapter widget width - presenter layout borderWidth
]
