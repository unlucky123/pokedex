package com.example.pokedex.ui.viewmodel

import androidx.compose.runtime.State
import androidx.compose.runtime.mutableStateOf
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.pokedex.data.model.PokemonDetail
import com.example.pokedex.data.model.PokemonEntry
import com.example.pokedex.data.repository.PokemonRepository
import kotlinx.coroutines.launch

class PokemonViewModel(private val repository: PokemonRepository) : ViewModel() {

    private val _pokemonList = mutableStateOf<List<PokemonEntry>>(emptyList())
    val pokemonList: State<List<PokemonEntry>> = _pokemonList

    private val _pokemonDetails = mutableStateOf<Map<String, PokemonDetail>>(emptyMap())
    val pokemonDetails: State<Map<String, PokemonDetail>> = _pokemonDetails

    private val _isLoading = mutableStateOf(false)
    val isLoading: State<Boolean> = _isLoading

    private val _error = mutableStateOf<String?>(null)
    val error: State<String?> = _error

    init {
        loadPokemonList()
    }

    fun loadPokemonList() {
        viewModelScope.launch {
            _isLoading.value = true
            _error.value = null
            try {
                val list = repository.getPokemonList(151, 0) // Load first 151 (Gen 1)
                _pokemonList.value = list
                // Optionally load details for each in parallel or on demand
            } catch (e: Exception) {
                _error.value = e.message ?: "Unknown error"
            } finally {
                _isLoading.value = false
            }
        }
    }

    fun loadPokemonDetail(name: String) {
        if (_pokemonDetails.value.containsKey(name)) return

        viewModelScope.launch {
            try {
                val detail = repository.getPokemonDetail(name)
                _pokemonDetails.value = _pokemonDetails.value + (name to detail)
            } catch (e: Exception) {
                // Handle error
            }
        }
    }
}
