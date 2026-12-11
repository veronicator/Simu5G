//
//                  Simu5G
//
// Authors: Giovanni Nardini, Giovanni Stea, Antonio Virdis (University of Pisa)
//
// This file is part of a software released under the license included in file
// "license.pdf". Please read LICENSE and README files before using it.
// The above files and the present reference are part of the software itself,
// and cannot be removed from it.
//

package simu5g.nodes.mec.MECOrchestrator;

//
// This module models the functionalities of the MEC orchestrator within a Multi-access Edge
// Computing (MEC) system. Specifically, it manages the dynamic instantiation and
// termination of MEC applications on the MEC hosts belonging to the MEC system. Upon
// receiving a MEC app instantiation request from the ~UALCMP module, this module is
// responsible for selecting the MEC host on which the MEC application is to be instantiated, according
// to a configurable policy.
//
simple MecOrchestratorApp
{
    parameters:
        @display("i=device/mainframe");
        @class("MecOrchestrator");

        string binderModule = default("binder");

        string localAddress = default(""); // local address; may be left empty ("")
        int localPort = default(1000);     // localPort number to listen on
		int tos = default(-1); // if not -1, set the Type Of Service (IPv4) / Traffic Class (IPv6) field of sent packets to this value


        string selectionPolicy @enum(MecHostBased,MecServiceBased,AvailableResourcesBased, MigrationSelectionBased) = default("MecServiceBased"); // available policies: "MecHostBased", "MecServiceBased", "AvailableResourcesBased"
        int mecHostIndex = default(0); // to be used with the MecHostBased policybased
        object mecHostList = default([]);
        object mecApplicationPackageList = default([]);

        // times to simulate lifecycle operations
        double onboardingTime @unit(s) = default(50ms);
        double instantiationTime @unit(s) = default(50ms);
        double terminationTime @unit(s) = default(50ms);
        double removalWaitingTime @unit(s) = default(20s);

        @signal[uplinkMigrationTime];
        @statistic[uplinkMigrationTime](title="uplink migration trigger time: mobility notification reception at AMS to trigger reception at MEO"; unit="s"; source="uplinkMigrationTime"; record=mean,vector,count);

        @signal[downlinkMigrationTimeTargetToMeo];
        @statistic[downlinkMigrationTimeTargetToMeo](title="downlink time to request relocation for a migrating app instance: target-host to MEO path (ACK reception)"; unit="s"; source="downlinkMigrationTimeTargetToMeo"; record=mean,vector,count);

        @signal[migrationContextDeferred];
        @statistic[migrationContextDeferred](source=migrationContextDeferred; record=count,vector; interpolationmode=none);
        
    gates:
        output socketOut;
        input socketIn;

        output toUALCMP;
        input fromUALCMP;
}
