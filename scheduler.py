import logging
from apscheduler.schedulers.blocking import BlockingScheduler
from models.contrato_status import ContratoStatus


logging.basicConfig(level=logging.INFO,
                    format="%(asctime)s - %(levelname)s - %(message)s",
                    force=True)

logger = logging.getLogger(__name__)

def atualizar_contratos():
    resultado = ContratoStatus.atualizar_status()

    logger.info("Contratos processados: inadimplentes=%s, regularizados=%s, liquidados=%s",
                resultado["inadimplentes"],
                resultado["regularizados"],
                resultado["liquidados"])

if __name__ == "__main__":
    scheduler = BlockingScheduler(timezone="America/Sao_Paulo")

    scheduler.add_job(atualizar_contratos, "cron", hour=0, minute=10,
                      id="atualizar_status_contratos",
                      max_instances=1, coalesce=True,
                      misfire_grace_time=3600)

    scheduler.start()