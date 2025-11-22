module escrow::escrow;

use sui::balance::{Self, Balance};
use std::type_name::{Self, TypeName};
use sui::coin::Coin;

public struct Escrow<phantom CoinA, phantom CoinB> has key {
    id: UID,
    deposit: Balance<CoinA>,
    requested_amount: u64,
    requested_coin_type: TypeName,
    receive: Balance<CoinB>,
    creator: address,
}

public fun create_escrow<CoinA, CoinB>(
    deposit_coin: Coin<CoinA>,
    requested_amount: u64, 
    ctx: &mut TxContext,
): Escrow<CoinA, CoinB> {
    let sender : address = ctx.sender(); // address yang panggil function ini
    
    let escrow: Escrow<CoinA, CoinB> = Escrow<CoinA, CoinB> {
        id: object::new(ctx),
        deposit: deposit_coin.into_balance(),
        requested_coin_type: std::type_name::with_defining_ids<CoinB>(),
        requested_amount: requested_amount,
        receive: balance::zero(),
        creator: sender,
    };

    escrow
}

public fun accept_escrow<CoinA, CoinB>(
    escrow: &mut Escrow<CoinA, CoinB>,
    deposit_coin: Coin<CoinB>,
    ctx: &mut TxContext,
): Coin<CoinA> {
    assert!(deposit_coin.value() >= escrow.requested_amount, 0); // pastikan bahwa amout sudah sesuai dengan yang di request
    assert!(escrow.requested_coin_type == std::type_name::with_defining_ids<CoinB>(), 1); // pastikan bahwa type coin sesuai dengan yang di request

    balance::join(&mut escrow.receive, deposit_coin.into_balance()); //masukin coin bob kedalam object   

    // karena semua syarat sudah terpenuhi, maka berikan Bob coin dari Alicenya
    let coin_a_amount = escrow.deposit.value();
    let coin_a = escrow.deposit.split(coin_a_amount);
    
    coin_a.into_coin(ctx)
}

public fun cancel_escrow(){
    
}

public fun complete_escrow<CoinA, CoinB>(
    escrow: &mut Escrow<CoinA, CoinB>,
    ctx: &mut TxContext,
): Coin<CoinB> {
    // pastikan bahwa escrow sudah lengkap
    let sender : address = ctx.sender();
    assert!(sender == escrow.creator, 0); // hanya creator yang bisa menyelesaikan escrow

    let coin_b= escrow.receive.split(escrow.requested_amount);
    coin_b.into_coin(ctx)
}