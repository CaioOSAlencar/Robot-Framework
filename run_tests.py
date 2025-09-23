#!/usr/bin/env python3
"""
Script de execução automatizada para os testes Robot Framework
Permite execução de diferentes suites com configurações específicas
"""

import os
import sys
import subprocess
import argparse
from datetime import datetime

class RobotTestRunner:
    def __init__(self):
        self.base_dir = os.path.dirname(os.path.abspath(__file__))
        self.results_dir = os.path.join(self.base_dir, "results")
        
    def ensure_results_dir(self):
        """Criar diretório de resultados se não existir"""
        if not os.path.exists(self.results_dir):
            os.makedirs(self.results_dir)
    
    def run_tests(self, suite="all", tags=None, parallel=False):
        """Executar testes com configurações específicas"""
        self.ensure_results_dir()
        
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        output_dir = os.path.join(self.results_dir, f"run_{timestamp}")
        
        # Comando base do Robot Framework
        cmd = [
            "robot",
            "--outputdir", output_dir,
            "--log", f"log_{timestamp}.html",
            "--report", f"report_{timestamp}.html",
            "--output", f"output_{timestamp}.xml"
        ]
        
        # Adicionar filtros por tags se especificado
        if tags:
            cmd.extend(["--include", tags])
        
        # Configurações para execução paralela
        if parallel:
            cmd.extend(["--processes", "4"])
        
        # Selecionar suite de testes
        if suite == "all":
            cmd.extend([
                "reqres_api_tests.robot",
                "config_tests.robot", 
                "ci_tests.robot"
            ])
        elif suite == "main":
            cmd.append("reqres_api_tests.robot")
        elif suite == "ci":
            cmd.append("ci_tests.robot")
        elif suite == "config":
            cmd.append("config_tests.robot")
        else:
            cmd.append(f"{suite}.robot")
        
        print(f"Executando: {' '.join(cmd)}")
        
        try:
            result = subprocess.run(cmd, cwd=self.base_dir, capture_output=True, text=True)
            print(f"Resultados salvos em: {output_dir}")
            
            if result.returncode == 0:
                print("✅ Todos os testes passaram!")
            else:
                print("❌ Alguns testes falharam")
                print(result.stdout)
                
            return result.returncode
            
        except Exception as e:
            print(f"Erro ao executar testes: {e}")
            return 1

def main():
    parser = argparse.ArgumentParser(description="Robot Framework Test Runner")
    parser.add_argument("--suite", default="all", 
                       choices=["all", "main", "ci", "config"],
                       help="Suite de testes para executar")
    parser.add_argument("--tags", help="Tags para filtrar testes")
    parser.add_argument("--parallel", action="store_true", 
                       help="Executar testes em paralelo")
    
    args = parser.parse_args()
    
    runner = RobotTestRunner()
    exit_code = runner.run_tests(
        suite=args.suite,
        tags=args.tags,
        parallel=args.parallel
    )
    
    sys.exit(exit_code)

if __name__ == "__main__":
    main()