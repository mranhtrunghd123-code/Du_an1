package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.Color;
import com.example.Shoe_Shop.repository.ColorRepository;

import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class ColorService {

    private static final Logger LOGGER = Logger.getLogger(ColorService.class.getName());
    private final ColorRepository repository = new ColorRepository();

    public List<Color> findAll(String keyword, int offset, int limit) {
        return repository.findAll(keyword, offset, limit);
    }

    public long count(String keyword) {
        return repository.count(keyword);
    }

    public Color findById(Integer id) {
        return repository.findById(id);
    }

    public Color newEntity() {
        Color entity = new Color();
        entity.setActive(true);
        return entity;
    }

    public Color createFormItem(String rawId, String code, String name, String activeValue) {
        Color entity = new Color();
        entity.setId(rawId == null || rawId.isBlank() ? null : parseId(rawId));
        entity.setCode(trim(code));
        entity.setName(trim(name));
        entity.setActive(Boolean.parseBoolean(activeValue));
        return entity;
    }

    public String save(String rawId, String code, String name, String activeValue) {
        Integer id = rawId == null || rawId.isBlank() ? null : parseId(rawId);
        code = trim(code);
        name = trim(name);

        if (rawId != null && !rawId.isBlank() && id == null) {
            return "Mã bản ghi không hợp lệ.";
        }
        if (id == null && (code == null || code.isBlank())) {
            long nextNum = repository.count(null) + 1;
            code = String.format("M%03d", nextNum);
            while (repository.codeExists(code, null)) {
                nextNum++;
                code = String.format("M%03d", nextNum);
            }
        }
        if (code == null || code.isBlank() || code.length() > 20) {
            return "Mã không được để trống và tối đa 20 ký tự.";
        }
        if (name == null || name.isBlank() || name.length() > 50) {
            return "Tên không được để trống và tối đa 50 ký tự.";
        }
        if (!"true".equals(activeValue) && !"false".equals(activeValue)) {
            return "Trạng thái không hợp lệ.";
        }

        Color entity;
        if (id == null) {
            entity = new Color();
        } else {
            try {
                entity = repository.findById(id);
            } catch (RuntimeException exception) {
                LOGGER.log(Level.SEVERE, "Không thể tải dữ liệu để cập nhật.", exception);
                return "Không thể tải dữ liệu cần cập nhật.";
            }
            if (entity == null) {
                return "Không tìm thấy dữ liệu cần cập nhật.";
            }
        }

        entity.setCode(code);
        entity.setName(name);
        entity.setActive(Boolean.parseBoolean(activeValue));
        try {
            if (repository.codeExists(code, id)) {
                return "Mã đã được sử dụng.";
            }
            repository.save(entity);
            return null;
        } catch (RuntimeException exception) {
            LOGGER.log(Level.SEVERE, "Không thể lưu dữ liệu.", exception);
            return "Không thể lưu dữ liệu. Vui lòng kiểm tra kết nối và cấu trúc cơ sở dữ liệu.";
        }
    }

    public boolean deactivate(Integer id) {
        Color entity = repository.findById(id);
        if (entity == null) {
            return false;
        }
        entity.setActive(!Boolean.TRUE.equals(entity.getActive()));
        repository.save(entity);
        return true;
    }

    private Integer parseId(String rawId) {
        try {
            int id = Integer.parseInt(rawId);
            return id > 0 ? id : null;
        } catch (NumberFormatException exception) {
            return null;
        }
    }

    private String trim(String value) {
        return value == null ? null : value.trim();
    }
}
