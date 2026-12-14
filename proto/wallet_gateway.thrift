/**
 * Внутренний шлюз для создания и чтения withdrawal и destination.
 */

namespace java   dev.vality.fistful.wallet_gateway
namespace erlang fistful.wgw

include "base.thrift"
include "fistful.thrift"
include "msgpack.thrift"
include "destination.thrift"
include "withdrawal.thrift"

typedef base.ID                   ID
typedef fistful.PartyID           PartyID
typedef fistful.WalletID          WalletID
typedef fistful.DestinationID     DestinationID
typedef fistful.WithdrawalID      WithdrawalID
typedef base.ExternalID           ExternalID
typedef base.Realm                Realm
typedef base.CurrencySymbolicCode CurrencySymbolicCode
typedef base.Resource             Resource

struct DestinationParams {
    1: required PartyID                  party_id
    2: required Realm                    realm
    3: required string                   name
    4: required CurrencySymbolicCode     currency
    5: required Resource                 resource
    6: optional ExternalID               external_id
    7: optional msgpack.Value            metadata
    8: optional destination.AuthData     auth_data
}

struct WithdrawalParams {
    1: required PartyID                  party_id
    2: required WalletID                 wallet_id
    3: required DestinationID            destination_id
    4: required base.Cash                body
    5: optional ExternalID               external_id
    6: optional withdrawal.Quote         quote
    7: optional msgpack.Value            metadata
    8: optional base.ContactInfo         contact_info
    9: optional base.ClientInfo          client_info
    10: optional base.ClientIdentity     client_identity
}

exception ExternalIDConflict {
    1: required ID         id
    2: required ExternalID external_id
}

exception InconsistentQuoteBody {
    1: required base.Cash quote_body
    2: required base.Cash withdrawal_body
}

service WalletGateway {

    destination.DestinationState CreateDestination(
        1: DestinationParams params
    )
        throws (
            1: fistful.PartyNotFound ex1
            2: fistful.CurrencyNotFound ex2
            3: fistful.PartyInaccessible ex3
            4: fistful.ForbiddenWithdrawalMethod ex4
            5: ExternalIDConflict ex5
        )

    destination.DestinationState GetDestination(
        1: DestinationID id
    )
        throws (
            1: fistful.DestinationNotFound ex1
        )

    destination.DestinationState GetDestinationByExternalID(
        1: PartyID party_id
        2: ExternalID external_id
    )
        throws (
            1: fistful.DestinationNotFound ex1
        )

    withdrawal.WithdrawalState CreateWithdrawal(
        1: WithdrawalParams params
    )
        throws (
            1: fistful.PartyNotFound ex1
            2: fistful.WalletNotFound ex2
            3: fistful.DestinationNotFound ex3
            4: fistful.WalletInaccessible ex4
            5: fistful.CustomerNotFound ex5
            6: fistful.ForbiddenOperationCurrency ex6
            7: fistful.ForbiddenOperationAmount ex7
            8: fistful.InvalidOperationAmount ex8
            9: withdrawal.InconsistentWithdrawalCurrency ex9
            10: withdrawal.NoDestinationResourceInfo ex10
            11: fistful.RealmsMismatch ex11
            12: fistful.ForbiddenWithdrawalMethod ex12
            13: ExternalIDConflict ex13
            14: InconsistentQuoteBody ex14
        )

    withdrawal.WithdrawalState GetWithdrawal(
        1: WithdrawalID id
    )
        throws (
            1: fistful.WithdrawalNotFound ex1
        )

    withdrawal.WithdrawalState GetWithdrawalByExternalID(
        1: PartyID party_id
        2: ExternalID external_id
    )
        throws (
            1: fistful.WithdrawalNotFound ex1
        )
}
