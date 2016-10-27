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

class AdaptiveStimRemove : public DefaultGUIModel
{

public:

  AdaptiveStimRemove(void);
  virtual
  ~AdaptiveStimRemove(void);

  // the main function runs every time step, contains model logic
  virtual void
  execute(void);

protected:

  // run each time model parameters are updated
  virtual void
  update(DefaultGUIModel::update_flags_t);

private:

  // parameters
  double mu;
  int Taps;
  double * Weights;
  double * StimHist;
  long count;
  double FiltSig;
  double Vm, Stim, error;
  int i;
  double dt;
};
