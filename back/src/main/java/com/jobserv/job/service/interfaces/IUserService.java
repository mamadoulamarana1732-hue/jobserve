package com.jobserv.job.service.interfaces;

import com.jobserv.job.dto.UserDTO;
import com.jobserv.job.dto.UserPostDTO;
import com.jobserv.job.entity.User;
import org.springframework.security.core.userdetails.UserDetailsService;

public interface IUserService extends
        IGetItem<User>,
        ICreate<User, UserDTO>,
        IUpdate<User, UserPostDTO>,
        IDelete,
        UserDetailsService
{
}
