"
I'm a Spec adapter for `SpWindowPresenter`.
"
Class {
	#name : #SpToploWindowAdapter,
	#superclass : #SpToploWindowLikeAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #activation }
SpToploWindowAdapter >> activate [
	"widget toFront"

	self flag: 
		#'toImplement - seem to have missing stuff in BlOSWindowSDL2HostSpace'
]

{ #category : #activation }
SpToploWindowAdapter >> isDisplayed [

	^ widget isVisible
]

{ #category : #testing }
SpToploWindowAdapter >> isMaximized [

	^ widget maximized
]

{ #category : #testing }
SpToploWindowAdapter >> isMinimized [

	^ widget minimized
]

{ #category : #testing }
SpToploWindowAdapter >> isTopWindow [

	^ widget isFocused
]

{ #category : #'window management' }
SpToploWindowAdapter >> maximize [

	widget maximize
]

{ #category : #'window management' }
SpToploWindowAdapter >> minimize [

	widget minimize
]

{ #category : #hook }
SpToploWindowAdapter >> newRootElement [

	^ SpToploWindowElement new
]

{ #category : #'window management' }
SpToploWindowAdapter >> resize: aPoint [

	widget extent: aPoint
]

{ #category : #'window management' }
SpToploWindowAdapter >> restore [

	widget show
]

{ #category : #accessing }
SpToploWindowAdapter >> widgetSpace [

	^ widget
]
