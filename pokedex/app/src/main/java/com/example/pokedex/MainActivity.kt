package com.example.pokedex

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.example.pokedex.data.remote.PokeApiService
import com.example.pokedex.data.repository.PokemonRepository
import com.example.pokedex.ui.components.PokemonDetailScreen
import com.example.pokedex.ui.components.PokemonList
import com.example.pokedex.ui.theme.PokedexTheme
import com.example.pokedex.ui.viewmodel.PokemonViewModel
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider

class MainActivity : ComponentActivity() {
    @OptIn(ExperimentalMaterial3Api::class)
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        
        val apiService = PokeApiService.create()
        val repository = PokemonRepository(apiService)
        val viewModelFactory = object : ViewModelProvider.Factory {
            override fun <T : ViewModel> create(modelClass: Class<T>): T {
                return PokemonViewModel(repository) as T
            }
        }

        setContent {
            PokedexTheme {
                val navController = rememberNavController()
                val viewModel: PokemonViewModel = viewModel(factory = viewModelFactory)
                
                NavHost(navController = navController, startDestination = "pokemon_list") {
                    composable("pokemon_list") {
                        Scaffold(
                            modifier = Modifier.fillMaxSize(),
                            topBar = {
                                TopAppBar(title = { Text("Pokedex") })
                            }
                        ) { innerPadding ->
                            Box(modifier = Modifier.padding(innerPadding)) {
                                PokemonList(
                                    viewModel = viewModel,
                                    onPokemonClick = { name ->
                                        navController.navigate("pokemon_detail/$name")
                                    }
                                )
                            }
                        }
                    }
                    composable(
                        "pokemon_detail/{pokemonName}",
                        arguments = listOf(navArgument("pokemonName") { type = NavType.StringType })
                    ) { backStackEntry ->
                        val pokemonName = backStackEntry.arguments?.getString("pokemonName") ?: ""
                        PokemonDetailScreen(
                            pokemonName = pokemonName,
                            viewModel = viewModel,
                            onBackClick = { navController.popBackStack() }
                        )
                    }
                }
            }
        }
    }
}
