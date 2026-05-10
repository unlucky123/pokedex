package com.example.pokedex.data.model

import com.google.gson.annotations.SerializedName

data class PokemonListResponse(
    val count: Int,
    val next: String?,
    val previous: String?,
    val results: List<PokemonEntry>
)

data class PokemonEntry(
    val name: String,
    val url: String
)

data class PokemonDetail(
    val id: Int,
    val name: String,
    val height: Int,
    val weight: Int,
    val types: List<TypeEntry>,
    val sprites: Sprites
)

data class TypeEntry(
    val slot: Int,
    val type: TypeName
)

data class TypeName(
    val name: String,
    val url: String
)

data class Sprites(
    @SerializedName("front_default")
    val frontDefault: String
)
