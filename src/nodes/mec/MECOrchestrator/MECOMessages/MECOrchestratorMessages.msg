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

import inet.common.INETDefs;
import inet.common.packet.chunk.Chunk;
import inet.networklayer.common.L3Address;
import common.LteCommon;
cplusplus {{
#include "nodes/mec/MECPlatform/MECServices/RNIService/resources/AssociateId.h"
#include "nodes/mec/utils/MecCommon.h"
#include <vector>

typedef std::vector<std::string> AppInstanceIdVector;
typedef std::vector<int> ContextIdVector;
}}

class AppInstanceIdVector { @existingClass; }
class ContextIdVector { @existingClass; }

namespace simu5g;

class AssociateId
{
    @existingClass;
    @opaque;
}

struct SockAddr {
    @existingClass;
    @opaque;
}
    

message MECOrchestratorMessage {
    int contextId; // identifier of the ueMecApp 
    int requestId; // used to inform the UALCMP to which request the response refers or to which UeId in case of migration
    int migrationId; // identifies one migration independently of the app context
    string type; // trigger of mecApp setup or termination 	 
    bool success;   
    simtime_t timestamp;
}

class MECMessage extends inet::FieldsChunk {
    chunkLength = inet::B(8);
        
    //type of message
    string type;
    simtime_t timestamp;
    
}

class CreateAppMessage extends MECMessage {

    unsigned int sno;
    
    //communication informations
    string sourceAddress;
    int	   sourcePort;   // added by Alessandro Noferi
    string destinationAddress;
    int	   destinationPort;   // added by Alessandro Noferi
    string destinationMecAppAddress;
    int	   destinationMecAppPort;   // added by Alessandro Noferi
    
    //instantiation informations
    string MEModuleType;			//path where to find the cModule of the MEApp to instantiate
    string MEModuleName;			//module class name of the MEApp to instantiate
    int contextId;
    int migrationId; // identifies the migration request; unused for regular app creation
    
    //identification information
    int ueAppID;
    
    //resources required
    double requiredDisk;
    double requiredRam;
    double requiredCpu;
    
    //service required
    string requiredService;
    //service provded
    string providedService;
    
}

class DeleteAppMessage extends MECMessage {
   
    unsigned int sno;
    
    //communication informations
    string sourceAddress;
    int	   sourcePort;   // added by Alessandro Noferi
    string destinationAddress;
    int	   destinationPort;   // added by Alessandro Noferi
    string destinationMecAppAddress;
    int	   destinationMecAppPort;   // added by Alessandro Noferi
    
    
    //instantiation informations
    string MEModuleType;			//path where to find the cModule of the MEApp to instantiate
    string MEModuleName;			//module class name of the MEApp to instantiate
    
    //identification information
    int ueAppID;
    int migrationId = -1;
    
    //resources required
    unsigned int requiredDisk;
    unsigned int requiredRam;
    double requiredCpu;
    
    //service required
    string requiredService;
}

class MigrateAppMessage extends MECMessage {
    
   	int mepmId;
   	string mepmAddress;
   
    unsigned int sno;

    int contextId;
    
}

class MigrateAppAckMessage extends MECMessage {
    
   	int mepmId;
   	string mepmAddress;
   	
    int contextId;
    int migrationId;
   
    unsigned int sno;
    
//    MecAppInstanceInfo appInfo;
    bool status;
    string instanceId;
    int moduleId;		// mec app instance omnet module id
    
    SockAddr endPoint;
    
}

class TriggerMigrationAppMessage extends MECMessage {
    // msg type: MIGRATE_MEAPP
    simtime_t notificationTimestamp;
   	
   	AssociateId associateId;	// type, value
   	AppInstanceIdVector appInstanceIds;	//mec app instance to migrate
    ContextIdVector contextIds;	// stable MEC application context identifiers
   	
   	MacNodeId srcCellId;
   	MacNodeId trgCellId;
   	
   	
}
