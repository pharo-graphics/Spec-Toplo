"
I'm a Spec adapter for `SpCodePresenter`.
"
Class {
	#name : #SpToploCodeAdapter,
	#superclass : #SpToploTextAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #adding }
SpToploCodeAdapter >> addTextSegmentDecoration: aDecorationSegment [

	| deco |
	deco := (AlbSubtextElement editorElement: widget next)
		        interval: aDecorationSegment interval;
		        background: aDecorationSegment highlightColor;
		        yourself.
	widget next frontLayer addChild: deco
]

{ #category : #factory }
SpToploCodeAdapter >> buildWidget [

	^ super buildWidget
		  styler: (SpToploCodeStyler new
			   workspace: model;
			   yourself);
		  yourself
]

{ #category : #testing }
SpToploCodeAdapter >> hasSyntaxHighlightEnabled [

	^ widget styler hasSyntaxHighlightEnabled
]

{ #category : #'updating widget' }
SpToploCodeAdapter >> insertPopoverAfterCurrentSelection: aPresenter style: styleName [

	| popover |
	popover := model newPopover
		           presenter: aPresenter;
		           yourself.
	popover build.
	styleName ifNotNil: [ popover addStyle: styleName ].
	popover adapter popupWindowHandler placement:
		(ToActionPlacement new action: [ :theWin :evt :aBoundsUpdater |
				 | theElem theRoot |
				 theElem := theWin anchorElement.
				 theRoot := theWin anchorRoot.
				 theWin position:
					 theElem next beneathLayer children first bounds inSpace bounds
						 right
					 @
					 theElem next beneathLayer children first bounds inSpace bounds
						 top ])
]

{ #category : #'updating widget' }
SpToploCodeAdapter >> interactionModel: anInteractionModel [
	"When a new interaction model is set in the presenter, this message is sent to the adapter.
	Note this is an anomaly in the general pattern.
	See: https://github.com/pharo-spec/Spec/issues/1567"

	self updateInteractionModel
]

{ #category : #'updating widget' }
SpToploCodeAdapter >> menuActions [
	"As with Morphic, the commands on the code come first, unless the application replaces them."

	model isOverrideContextMenu ifTrue: [ ^ super menuActions ].
	^ SpActionGroup new
		  beRoot;
		  add: model rootCommandsGroup;
		  add: super menuActions;
		  yourself
]

{ #category : #'updating widget' }
SpToploCodeAdapter >> refreshStyling [

	widget requestTextStyle
]

{ #category : #removing }
SpToploCodeAdapter >> removeAllTextSegmentDecorations [

	widget next frontLayer removeChildren
]

{ #category : #initialization }
SpToploCodeAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model
		whenLineNumbersChangedDo: [ self updateLineNumbers ];
		whenSyntaxHighlightChangedDo: [ self updateSyntaxHighlight ]
]

{ #category : #initialization }
SpToploCodeAdapter >> subscribeToWidget [

	super subscribeToWidget.

	self
		subscribeToWidgetEvent: ToAlbumSaveAcceptedEvent
		do: [ :event | model triggerSubmitAction ]
]

{ #category : #protocol }
SpToploCodeAdapter >> takeKeyboardFocus [
	self flag: #toImplement
]

{ #category : #initialization }
SpToploCodeAdapter >> updateAll [

	super updateAll.

	self
		updateLineNumbers;
		updateSyntaxHighlight;
		updateInteractionModel
]

{ #category : #'updating widget' }
SpToploCodeAdapter >> updateInteractionModel [

	model interactionModel isScripting
		ifTrue: [ self updateStylerForScripting ]
		ifFalse: [
				self updateStylerFor: model interactionModel behavior.
				widget
					withSaveCapability;
					whenSaveRequestedDo: [ :saveRequested | saveRequested accepted: true ] ]
]

{ #category : #'updating widget' }
SpToploCodeAdapter >> updateLineNumbers [

	model hasLineNumbers
		ifTrue: [ widget withRowNumbers ]
		ifFalse: [ widget withoutRowNumbers ]
]

{ #category : #'updating widget' }
SpToploCodeAdapter >> updateStylerFor: aBehavior [

	widget styler
		isScripting: false;
		classOrMetaClass: aBehavior.

	widget requestTextStyle
]

{ #category : #'updating widget' }
SpToploCodeAdapter >> updateStylerForScripting [

	widget styler
		isScripting: true;
		classOrMetaClass: nil.

	widget requestTextStyle
]

{ #category : #'updating widget' }
SpToploCodeAdapter >> updateSyntaxHighlight [

	widget styler hasSyntaxHighlight: model hasSyntaxHighlight
]

{ #category : #protocol }
SpToploCodeAdapter >> userActionDuring: aBlock [

	aBlock value
]
