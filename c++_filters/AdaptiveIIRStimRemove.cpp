/*
=========================================================================
Module Name: AdaptiveIIRStimRemove
Module Version: v1.0

Affiliation: University of Minnesota Department of Biomedical Engineering
Author: Kenneth Louie

Description: 
	Implementation of an adaptive IIR filter for stimulation removal.
Taking the history of stimulation, the filter will make an estimated 
model of the stimuluation artifact using the first set of weights. The
stimulation artifact model is further refined using a second set of weights.
With the weights set to 0 initially, the error between the model and the 
actual neural signal will be large. Using the error, the weights of the
filter will be modified until it captures the stimulation artifact fairly
well. 
	
Notes:

Changelog:
	-2016/10/28 - v1.0 - Initial version of the module.

=========================================================================
*/

#include <AdaptiveIIRStimRemove.h>
#include <QtGui>
#include <stdlib.h>
#include <stdio.h>
#include <math.h>
extern "C" Plugin::Object *
createRTXIPlugin(void)
{
  return new AdaptiveIIRStimRemove();
}


// Set input andd outputs for the module.
// Also include parameters for the filter
static DefaultGUIModel::variable_t vars[] =
{
	//INPUTS
	{ "Vm", "Voltage",DefaultGUIModel::INPUT,},
    { "Stim", "Stimulus",DefaultGUIModel::INPUT,}, 
	//OUTPUTS
    {"FiltSig", "V",DefaultGUIModel::OUTPUT,},
    {"StimEst", "V",DefaultGUIModel::OUTPUT,},
	//PARAMETERS
    { "mu", "Learning Rate",DefaultGUIModel::PARAMETER | DefaultGUIModel::DOUBLE,},
    { "Taps", "Number of Delay Taps",DefaultGUIModel::PARAMETER | DefaultGUIModel::DOUBLE,},
};

// Necessary variable to be passed into the constructor
static size_t num_vars = sizeof(vars)/sizeof(DefaultGUIModel::variable_t);

// Constructor 
// Creates the module object with default values for the parameters of the filter
AdaptiveIIRStimRemove::AdaptiveIIRStimRemove(void):DefaultGUIModel("AdaptiveIIRStimRemove",::vars,::num_vars)
{
	mu = 0.001;	// Learning rate
    Taps = 8;	// Default delay taps
	
	// Set pop-up box details for the module
	setWhatsThis(  "<p><b>AdaptiveStimRemove:</b><br>This module adaptively fits and removes sitmulus artifacts. "
	"It has two parameters,<br>mu: Controls the rate of adaptation.<br>Taps: number of time delays it uses to update</p>");
	
	// Call create gui function and update the system
	createGUI(vars, num_vars);
	update(INIT);
	refresh();
}

// Destructor
AdaptiveIIRStimRemove::~AdaptiveIIRStimRemove(void)
{
}


/*
This function will adapt it's weights to remove the stimulus artifact.
Taking in the recorded neural signal and a stimulation indicator, it will store
the stimulation indicatorin a history array. After weighting the stimulation history
array it produces a estimation of the signal. The difference between the neural signal
and the estimated signal is the final output, also called the filtered signal.
*/
void AdaptiveIIRStimRemove::execute(void)
{
	// Build estimated stimulation artifact
	Vm = input(0);					// Recorded neural response voltage
	Stim = input(1);				// Stimulation indicator
	StimHist[count%Taps] = Stim;	// Keep rewriting the stimulation history array.
									// This array will never be larger than the number of Taps
	sigModel_init[count%Taps] = 0.0;// Initial value of modeled neural signal at this time point
	
	// Build the inital neural signal model by looking back "Taps" number of history points 
	// and multiplying the stimulation history array by the first weights
	for(int i = 0; i<Taps; i++)
	{
		sigModel_init[count%Taps] += StimHist[(count-i)%Taps]*Weights1[i];
	}
	
	// Refine the neural signal model by multiplying the signal model by the second set of weights
	sigModel = sigModel_init
	for (int j = 0; j<Taps; j++)
	{
		sigModel += sigModel_init[(count-j)%Taps]*Weights2[j];  
	}
	
	// Calculate the difference between the signal model and the neural signal
	// The signal model will be 0's until there is stimulation in which case a stim artifact model
	// is made. Thus subtracting it from the neural signal should remove the stimulation artifact
	filtSig = Vm-sigModel;
	
	// Update the weights
	for(int k = 0; k<Taps; k++)
	{
		Weights1[k] += mu*StimHist[(count-k)%Taps]*filtSig;
		Weights2[k] += mu*sigModel_init[(count-k)%Taps]*filtSig;
	}
	
	// Set outputs and update counter variable
	output(0)=filtSig;
	output(1)=sigModel;
	count++;
}

// Function is called when the module is created, modified, or paused.
void AdaptiveIIRStimRemove::update(DefaultGUIModel::update_flags_t flag)
{
	switch (flag)
	{
		// Module instantiated
		case INIT:
			setParameter("mu", QString::number(mu));	// Unitless
			setParameter("Taps", QString::number(Taps));// Number of sample points to average over
			break;
		// Module parameters modified
		case MODIFY:
			mu = getParameter("mu").toDouble() ;	// Unitless
			Taps = getParameter("Taps").toInt() ;	// Number of sample points to average over
			break;
		// Module is paused
		case PAUSE:
			output(0)=0.0;
			output(1)=0.0;
		// Default behavior
		default:
			break;
    }
	
	// Set update time
	dt = RT::System::getInstance()->getPeriod() * 1e-9; // run time in s

	// Set count to be the number of taps. This is done because we are going to immediate
	// start to look in the history, even though they are 0's
	count=Taps;
	
	// Instantiate double arrays for filter variables
	StimHist = new double [Taps];
	Weights1 = new double [Taps];
	Weights2 = new double [Taps];
	sigModel_init = new double [Taps];
	
	// Initialize filter variable arrays
	for(int i = 0; i<Taps; i++)
	{ 
		StimHist[i] = 0.0;
		Weights1[i] = 0.0;		
		Weights2[i] = 0.0;
		sigModel_init[i] = 0.0;
	} 
}
