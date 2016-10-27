/*
=========================================================================
Module Name: AdaptiveStimRemove

Module Version: v1.0

Date: 2014-06-05

Created by: Vivek Nagaraj

Description: This module tracks instantaneous frequency of pathological 
oscillations by identifying the interval between burst events.

Analysis File: none

References: none 

Notes:

Changelog:
	-v1.0-Initial version of the module.

=========================================================================
*/

#include <AdaptiveStimRemove.h>
//#include <qwhatsthis.h>
#include <QtGui>
#include <stdlib.h>
#include <stdio.h>
#include <math.h>
extern "C" Plugin::Object *
createRTXIPlugin(void)
{
  return new AdaptiveStimRemove();
}


static DefaultGUIModel::variable_t vars[] =
//+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
  {
  
//INPUTS
    { "Vm", "Voltage",DefaultGUIModel::INPUT,},
    { "Stim", "Stimulus",DefaultGUIModel::INPUT,},

    
//OUTPUTS
    {"FiltSig", "V",DefaultGUIModel::OUTPUT,},
    {"StimEst", "V",DefaultGUIModel::OUTPUT,},
   
//PARAMETERS
    { "mu", "RateForUpdating",DefaultGUIModel::PARAMETER | DefaultGUIModel::DOUBLE,},
    { "Taps", "Number of Delay Taps",DefaultGUIModel::PARAMETER | DefaultGUIModel::DOUBLE,},

//+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
   };

// some necessary variable
static size_t num_vars = sizeof(vars) / sizeof(DefaultGUIModel::variable_t);

// constructor 
// provides default values for paramters, calls update(INIT)
AdaptiveStimRemove::AdaptiveStimRemove(void) :
//+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
  DefaultGUIModel("AdaptiveStimRemove", ::vars, ::num_vars)
{
     mu=0.001;
     Taps=8;
	
//QWhatsThis::add(
//      this,
setWhatsThis(  "<p><b>AdaptiveStimRemove:</b><br>This module adaptively fits and removes sitmulus artifacts. "
        "It has two parameters,<br>"
        "mu: Controls the rate of adaptation.<br>"
        "Taps: number of time delays it uses to update</p>");
  createGUI(vars, num_vars);
  update( INIT);
  refresh();
//+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
}

AdaptiveStimRemove::~AdaptiveStimRemove(void)
{
}

// execute is run every time step
void AdaptiveStimRemove::execute(void)
//+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
{

  // Spike
  Vm = input(0);
  Stim = input(1);
  StimHist[count%Taps] = Stim;
  FiltSig = 0.0;

  for(i=0; i<Taps; i++)
  {
	FiltSig+=StimHist[(count-i)%Taps]*Weights[i];
  }
  error = Vm-FiltSig;
  for(i=0; i<Taps; i++)
  {
	Weights[i] += mu*StimHist[(count-i)%Taps]*error;
  }
  output(0)=error;
  output(1)=FiltSig;
  count++;
//+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
}

void
AdaptiveStimRemove::update(DefaultGUIModel::update_flags_t flag)
//+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
{
  switch (flag)
    {
  case INIT:
    setParameter("mu", QString::number(mu)); // Unitless
    setParameter("Taps", QString::number(Taps)); // Number of IBIs to average over
    break;
  case MODIFY:
    mu = getParameter("mu").toDouble() ; // Unitless
    Taps = getParameter("Taps").toInt() ; // Number of ISIs to average over
    break;

  case PAUSE:
	output(0)=0.0;
	output(1)=0.0;
  default:
    break;
    }
	dt = RT::System::getInstance()->getPeriod() * 1e-9; // run time in s

	count=Taps;
	StimHist = new double [Taps];
	Weights = new double [Taps];
	for(i=0; i<Taps; i++)
	{ 
		StimHist[i] = 0.0;
		Weights[i] = 0.0;		
	} 
//+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
}
