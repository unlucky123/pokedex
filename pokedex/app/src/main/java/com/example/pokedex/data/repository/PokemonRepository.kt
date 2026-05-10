package com.example.pokedex.data.repository

import com.example.pokedex.data.model.PokemonDetail
import com.example.pokedex.data.model.PokemonEntry
import com.example.pokedex.data.remote.PokeApiService

class PokemonRepository(private val apiService: PokeApiService) {
    suspend fun getPokemonList(limit: Int, offset: Int): List<PokemonEntry> {
        return apiService.getPokemonList(limit, offset).results
    }

    suspend fun getPokemonDetail(name: String): PokemonDetail {
        return apiService.getPokemonDetail(name)
    }
}
