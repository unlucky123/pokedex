package com.example.pokedex.ui.components

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.capitalize
import androidx.compose.ui.text.intl.Locale
import androidx.compose.ui.unit.dp
import coil.compose.AsyncImage
import com.example.pokedex.data.model.PokemonEntry
import com.example.pokedex.ui.viewmodel.PokemonViewModel

@Composable
fun PokemonList(viewModel: PokemonViewModel, onPokemonClick: (String) -> Unit) {
    val pokemonList = viewModel.pokemonList.value
    val isLoading = viewModel.isLoading.value
    val error = viewModel.error.value

    Box(modifier = Modifier.fillMaxSize()) {
        if (isLoading && pokemonList.isEmpty()) {
            CircularProgressIndicator(modifier = Modifier.align(Alignment.Center))
        } else if (error != null) {
            Text(text = error, modifier = Modifier.align(Alignment.Center), color = MaterialTheme.colorScheme.error)
        } else {
            LazyColumn(
                modifier = Modifier.fillMaxSize(),
                contentPadding = PaddingValues(16.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                items(pokemonList) { entry ->
                    PokemonItem(entry, viewModel, onPokemonClick)
                }
            }
        }
    }
}

@Composable
fun PokemonItem(
    entry: PokemonEntry,
    viewModel: PokemonViewModel,
    onClick: (String) -> Unit
) {
    val details = viewModel.pokemonDetails.value[entry.name]

    LaunchedEffect(entry.name) {
        viewModel.loadPokemonDetail(entry.name)
    }

    Card(
        modifier = Modifier
            .fillMaxWidth()
            .clickable { onClick(entry.name) },
        elevation = CardDefaults.cardElevation(defaultElevation = 4.dp)
    ) {
        Row(
            modifier = Modifier
                .padding(16.dp)
                .fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically
        ) {
            details?.let {
                AsyncImage(
                    model = it.sprites.frontDefault,
                    contentDescription = it.name,
                    modifier = Modifier.size(64.dp)
                )
            } ?: Box(modifier = Modifier.size(64.dp))

            Spacer(modifier = Modifier.width(16.dp))

            Text(
                text = entry.name.capitalize(Locale.current),
                style = MaterialTheme.typography.titleMedium
            )
        }
    }
}
