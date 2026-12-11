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


package simu5g.apps.mec.MecCbrApp;

import inet.applications.contract.IApp;

//
// This application is to be instantiated on the UE side. It requires that a ~DeviceApp is
// also instantiated at the UE. This module requests the ~DeviceApp to instantiate a
// ~MECResponseApp in the MEC system.
// Once the peer MEC application is up and running, this module sends periodic messages to
// the MEC application and waits for a response. It collects metrics such as round-trip time.
//
simple UERequestCbrApp like IApp
{
    parameters:
        @display("i=block/source");

        string binderModule = default("binder");

        //connection infos
        int localPort = default(4000);
        int deviceAppPort = default(4000); // port of the DeviceApp
        string deviceAppAddress; // ipAddress of the DeviceApp

        int requestPacketSize @unit(B) = default(10B);

        int tos = default(-1); // if not -1, set the Type Of Service (IPv4) / Traffic Class (IPv6) field of sent packets to this value

        //autoscheduling infos
        double period @unit("s") = default(0.2s);
        double startTime @unit("s") = default(0s);
        double stopTime @unit("s") = default(120s);

        string mecAppName = default("MECResponseCbrApp");

        // stats

        @signal[responseTime];
        @statistic[responseTime](title="responseTime"; unit="s"; source="responseTime"; record=stats,mean,vector,count);

        @signal[processingTime];
        @statistic[processingTime](title="processingTime"; unit="s"; source="processingTime"; record=stats,mean,vector);

        @signal[serviceResponseTime];
        @statistic[serviceResponseTime](title="serviceResponseTime"; unit="s"; source="serviceResponseTime"; record=stats,mean,vector);

        @signal[upLinkTime];
        @statistic[upLinkTime](title="upLinkTime"; unit="s"; source="upLinkTime"; record=stats,mean,vector);

        @signal[downLinkTime];
        @statistic[downLinkTime](title="downLinkTime"; unit="s"; source="downLinkTime"; record=stats,mean,vector);

        @signal[instantiationTime];
        @statistic[instantiationTime](title="appInstantiationTime"; unit="s"; source="instantiationTime"; record=stats,mean);

        @signal[migrationTime];
        @statistic[migrationTime](title="appMigrationTime"; unit="s"; source="migrationTime"; record=vector,mean,count);

        @signal[migrationTimeTotal];
        @statistic[migrationTimeTotal](title="appMigrationTimeTotal"; unit="s"; source="migrationTimeTotal"; record=vector,mean);

        @signal[updateUEAppTime];
        @statistic[updateUEAppTime](title="Time to update UE application endpoint after MECApp instance migration completion"; unit="s"; source="updateUEAppTime"; record=vector,mean);

    gates:
        output socketOut;
        input socketIn;
}

