import { Router } from 'express';
import { mahasiswaController } from '../controllers/mahasiswa.controller.js';

const router = Router();

router.get('/', mahasiswaController.getAll);
router.get('/:id', mahasiswaController.getById);
router.post('/', mahasiswaController.create);
router.put('/:id', mahasiswaController.update);
router.delete('/:id', mahasiswaController.remove);

export default router;
