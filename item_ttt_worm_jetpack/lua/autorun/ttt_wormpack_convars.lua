
if not ConVarExists( "ttt_wormpack_fuel" ) then
    CreateConVar( "ttt_wormpack_fuel", 15, FCVAR_ARCHIVE + FCVAR_REPLICATED, "number of seconds of fuel the wormpack has", 1, nil )
    CreateConVar( "ttt_wormpack_sustain", 0, FCVAR_ARCHIVE + FCVAR_REPLICATED, "sets if the wormpack can be reactivated if you land", 0, 1 )
    CreateConVar( "ttt_wormpack_flightpower", 13, FCVAR_ARCHIVE + FCVAR_REPLICATED, "the strength of the wormpack's upward velocity", 7, nil )
    CreateConVar( "ttt_wormpack_accelpower", 4, FCVAR_ARCHIVE + FCVAR_REPLICATED, "the strength of the wormpack's direction velocity when holding back or forward", 0, nil )
    CreateConVar( "ttt_wormpack_autostart_thresh", 0.8, FCVAR_ARCHIVE + FCVAR_REPLICATED, "how long the user has to be airborn to activate the pack without double tapping space (in seconds)", 0.5, 10 )
    CreateConVar( "ttt_wormpack_landguard_thresh", 1.5, FCVAR_ARCHIVE + FCVAR_REPLICATED, "how long the user has to be using the wormpack to land with it (in seconds)", 0, 10 )
end