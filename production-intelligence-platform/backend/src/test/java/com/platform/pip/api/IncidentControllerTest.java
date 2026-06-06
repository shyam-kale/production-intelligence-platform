package com.platform.pip.api;

import com.platform.pip.application.service.IncidentService;
import com.platform.pip.api.controller.IncidentController;
import com.platform.pip.domain.model.Incident;
import com.platform.pip.infrastructure.security.JwtAuthFilter;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.FilterType;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Instant;
import java.util.List;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(
    controllers = IncidentController.class,
    excludeFilters = @ComponentScan.Filter(type = FilterType.ASSIGNABLE_TYPE, classes = JwtAuthFilter.class)
)
class IncidentControllerTest {

    @Autowired MockMvc mockMvc;
    @MockBean  IncidentService incidentService;

    @Test
    @WithMockUser(roles = "VIEWER")
    void listIncidents_returns200() throws Exception {
        Incident incident = Incident.builder()
            .incidentUuid("test-uuid-1")
            .title("Test Incident")
            .severity(Incident.Severity.HIGH)
            .status(Incident.IncidentStatus.OPEN)
            .type(Incident.IncidentType.ERROR_SPIKE)
            .detectedAt(Instant.now())
            .build();

        when(incidentService.list(any(), any(), any(), any(), any(), any(), any(Pageable.class)))
            .thenReturn(new PageImpl<>(List.of(incident)));

        mockMvc.perform(get("/api/v1/incidents"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.content[0].incidentUuid").value("test-uuid-1"))
            .andExpect(jsonPath("$.content[0].severity").value("HIGH"));
    }

    @Test
    @WithMockUser(roles = "VIEWER")
    void getStats_returns200() throws Exception {
        when(incidentService.getDashboardStats())
            .thenReturn(new IncidentService.DashboardStats(5L, 2L, 3L));

        mockMvc.perform(get("/api/v1/incidents/stats"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.activeIncidents").value(5))
            .andExpect(jsonPath("$.criticalIncidents").value(2))
            .andExpect(jsonPath("$.firingAlerts").value(3));
    }

    @Test
    void listIncidents_returns401_whenUnauthenticated() throws Exception {
        mockMvc.perform(get("/api/v1/incidents"))
            .andExpect(status().isUnauthorized());
    }
}
