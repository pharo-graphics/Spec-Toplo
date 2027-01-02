"
I am an abstract superclass for Spec-Toplo adapter tests that run against a Toplo SpApplication managed by SpToploBackendForTest.
"
Class {
	#name : #SpToploAbstractAdapterTest,
	#superclass : #TestCase,
	#instVars : [
		'application',
		'backend'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #testing }
SpToploAbstractAdapterTest class >> isAbstract [

	^ self == SpToploAbstractAdapterTest
]

{ #category : #helpers }
SpToploAbstractAdapterTest >> menuEntriesOf: aPresenter [
	"Answer the names of the entries of the context menu, in one array for each group."

	^ (aPresenter adapter menuPresenterIfAbsent: [ self fail: 'There is no menu' ]) menuGroups collect: [ :group | group menuItems collect: [ :item | item name ] as: Array ] as: Array
]

{ #category : #running }
SpToploAbstractAdapterTest >> runCase [

	SpPresenter disableExtentRememberingDuring: [
		backend := SpToploBackendForTest new.
		backend runTestWithApplication: [ :testApplication |
			application := testApplication.
			super runCase ] ]
]

{ #category : #helpers }
SpToploAbstractAdapterTest >> waitUntilUIRedrawed [

	backend waitUntilUIRedrawed
]
