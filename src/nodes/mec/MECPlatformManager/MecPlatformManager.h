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

#ifndef __MECPLATFORMMANAGER_H_
#define __MECPLATFORMMANAGER_H_

#include <omnetpp.h>
#include <inet/common/ModuleRefByPar.h>
#include <inet/common/packet/ChunkQueue.h>

#include "common/LteCommon.h"
#include "nodes/mec/utils/MecCommon.h"
#include "nodes/mec/MECOrchestrator/MECOMessages/MECOrchestratorMessages_m.h"
#include "nodes/mec/MECPlatform/MecServiceMessages_m.h"
#include "nodes/mec/MECPlatform/MecServiceMessage_Types.h"
#include "nodes/mec/VirtualisationInfrastructureManager/VirtualisationInfrastructureManager.h"
#include "nodes/mec/MECPlatform/ServiceRegistry/ServiceRegistry.h"
#include "nodes/mec/MECPlatform/MECServices/RNIService/resources/AssociateId.h"

namespace simu5g {

using namespace inet;
using namespace omnetpp;

//
// simple module implementing the MEC platform manager (MECPM) entity of a
// MEC system. It does not follow the ETSI specs, but acts only as a
// passthrough between the MEC orchestrator and the MEC host modules
//
// The mecOrchestrator module is used to link the MECPM with the MEC orchestrator

class ServiceRegistry;
class MecOrchestrator;
class HostMobilityService;
class ApplicationMobilityService;
class RNIService;
class LocationService;

class MecPlatformManager : public cSimpleModule, public inet::TcpSocket::ICallback
{
    // time to establish a connection with MEO
    simsignal_t meoConnectionTimeSignal_;
    // delay to update mec host serving area at the MEO
    simsignal_t delayUpdateAreaSignal_;
    simsignal_t downlinkMigrationTimeSignal_;
    simsignal_t migrationPktSizeSignal_;

    simtime_t startMeoConnection;
    simtime_t startUpdateServingArea;

  protected:
    inet::ModuleRefByPar<MecOrchestrator> mecOrchestrator;
    inet::ModuleRefByPar<VirtualisationInfrastructureManager> vim;
    inet::ModuleRefByPar<ServiceRegistry> serviceRegistry;

    HostMobilityService *hms = nullptr;
    ApplicationMobilityService *ams = nullptr;
    RNIService *rnis = nullptr;
    LocationService *ls = nullptr;

    inet::L3Address mepmAddress_;

    inet::L3Address meoAddress_;   // destination IP address to connect to the UALCMP
    int meoDestPort_;
    inet::TcpSocket meoSocket_;

    std::map<int, inet::ChunkQueue> socketQueue;

    /* inet::TcpSocket::CallbackInterface callback methods */
    void socketDataArrived(inet::TcpSocket *socket, inet::Packet *msg, bool urgent) override;
    void socketAvailable(inet::TcpSocket *socket, inet::TcpAvailableInfo *availableInfo) override { socket->accept(availableInfo->getNewSocketId()); }
    void socketEstablished(inet::TcpSocket *socket) override;
    void socketPeerClosed(inet::TcpSocket *socket) override {}
    void socketClosed(inet::TcpSocket *socket) override {}
    void socketFailure(inet::TcpSocket *socket, int code) override {}
    void socketStatusArrived(inet::TcpSocket *socket, inet::TcpStatusInfo *status) override {}
    void socketDeleted(inet::TcpSocket *socket) override {}

  public:

    int numInitStages() const override { return inet::NUM_INIT_STAGES; }
    void initialize(int stage) override;
    void handleMessage(cMessage *msg) override;
    void finish() override {}

    /* instantiating the requested MECApp
     *
     * The argument is a message even if it is called as a direct method call from the
     * MEC orchestrator. It could be useful in the future if the MECPM were enriched
     * with gates and deeper functionalities.
     *
     * For the instantiateMEApp method:
     * @return MecAppInstanceInfo structure with the endpoint of the MEC app.
     *
     * For the instantiateEmulatedMEApp method only a bool is returned, since the endpoint
     * is known at the MEC orchestrator (in the appDescriptor)
     */
    // instantiating the MEC app
    MecAppInstanceInfo *instantiateMEApp(CreateAppMessage *msg);    // old version, to be removed after implementing everything
    bool instantiateEmulatedMEApp(CreateAppMessage *msg);
    // terminating the corresponding MEC app
    bool terminateMEApp(DeleteAppMessage *msg);
    bool terminateEmulatedMEApp(DeleteAppMessage *msg);

    // method called when the mobile MEC host performs the handover, to migrate all MEC apps other MEC hosts (source mepm)
    void migrateMecAppsReq();
    // method to instantiate a migrated MEC app on the target MEC host (trg mepm)
    void instantiateMigratingMecApp(cMessage *msg);
    // method to trigger the migration of a MEC app after UE handover
    // - id Ue performing handover - target mecHost/gNB
    void triggerMecAppMigration(simtime_t startMigration, simtime_t notificationTimestamp, AssociateId associateId, std::vector<int> contextIds, MacNodeId srcEcgi, MacNodeId trgEcgi);
    /*
     * method to trigger the migration of a MEC app instances after MEC host handover
     * @trgCellId: source cell id of mec host before cell change
     */
    void triggerMecAppsMigration(simtime_t startMigration, simtime_t notificationTimestamp, std::vector<int> contextIds, MacNodeId trgCellId);

    /* stop and remove MecApp instance from the MecHost after migration
     * triggered by a message from MEO*/
    void stopMigratedMecApp(cMessage *msg);

    const std::vector<ServiceInfo> *getAvailableMecServices() const;

    /*
     * method called by the MEC service to notify its presence to the MEC system
     */
    void registerMecService(ServiceDescriptor&) const;
    bool isMecHostServingCell(const std::string& mecHostName, MacNodeId cellId) const;

    /*
     * method called by the Mec Service to register its reference ptr to mepm
     */
    void registerMecServiceReference(MecServiceBase *mecService, std::string mecServiceName);

    // HMS
     /*
     * method to update the serving area of the mobile MEC host performing the handover
     */
    void updateServingArea(std::string mecHostName, MacNodeId srcCell, MacNodeId trgCell);
    void manageUpdateServingAreaResponse(cMessage *msg);

    inet::L3Address getMepmAddress() {
        return mepmAddress_;
    }
};

} //namespace

#endif
