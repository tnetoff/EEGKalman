/*
=========================================================================
Module Name: AdaptiveIIRStimRemove
Module Version: v1.0

Affiliation: University of Minnesota Department of Biomedical Engineering
Author: Kenneth Louie

Description: 
	Header file for the adaptive IIR filter for stimulation removal.
	
Notes:

Changelog:
	-2016/10/28 - v1.0 - Initial version of the module.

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
  double Vm, Stim;
};
