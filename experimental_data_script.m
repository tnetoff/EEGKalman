clear all; close all; clc;

% Load experimental periodic stim
load('Experimental_Data/PeriodicStimData.mat');

% Find stim times
stimTime = findStimTime(PeriodicStimData(:,1));


