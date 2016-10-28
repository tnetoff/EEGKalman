/*
=========================================================================
Module Name: AdaptiveStimRemove

Module Version: v1.0

Date: 2011-10-07

Created by: Theoden Netoff

Description: This module detects spikes crossing a threshold. 0-below, 1-just crossed up, 2-above threshold, 3-just crossed down, 4-stayed above threshold for more than 100msec

Analysis File: none

References: none 

Notes:

Changelog:
	-v1.0-Initial version of the module.

=========================================================================
*/
#include <default_gui_model.h>

class AdaptiveIIRStimRemove : public DefaultGUIModel
{

public:

  AdaptiveIIRStimRemove(void);			// Constructor
  virtual ~AdaptiveIIRStimRemove(void);	// Destructor

  // the main function runs every time step, contains model logic
  virtual void execute(void);

protected:

  // run each time model parameters are updated
  virtual void update(DefaultGUIModel::update_flags_t);

private:

  // Module parameter
  double mu;
  
  // Module variables
  long count;
  double dt;
  
  // Filter parameters
  int Taps;
  
  // Filter variables
  double  Weights1, Weights2;
  double  StimHist;
  double  sigModel_init, sigModel, filtSig;
  
  // Input variables
  double Vm, Stim
};
